from io import BytesIO
import logging

from rest_framework import viewsets
from rest_framework.decorators import api_view
from rest_framework.response import Response
from django.views.decorators.csrf import csrf_exempt
from django.utils import timezone
from .models import (
    Veli,
    Ogrenci,
    Ogretmen,
    Ders,
    Gelisim,
    StudyPlan,
    StudyProgram,
    AttendanceRecord,
    Notification,
    Homework,
    Duyuru,
)
from .serializers import (
    VeliSerializer, OgrenciSerializer, OgretmenSerializer,
    DersSerializer, NotificationSerializer
)
import json
from datetime import date, datetime,timedelta
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas
from django.core.mail import EmailMessage
from django.conf import settings

logger = logging.getLogger(__name__)


@api_view(["GET"])
def get_general_announcements(request):
    announcements = Duyuru.objects.filter(yayinlandi=True).values("id", "baslik", "icerik")
    return Response({"status": "ok", "data": list(announcements)})

# ---------------------------------------------------------
# LOGIN
# ---------------------------------------------------------
@csrf_exempt
@api_view(['POST'])
def login_user(request):
    email = (request.data.get('email') or "").strip()
    password = str(request.data.get('password') or "").strip()

    for model, role in [(Ogrenci, "ogrenci"), (Veli, "veli"), (Ogretmen, "ogretmen")]:
        user = model.objects.filter(email=email).first()
        if user:
            if str(user.sifre).strip() == password:
                return Response({
                    "status": "ok",
                    "role": role,
                    "isim": user.isim,
                    "soyisim": user.soyisim,
                    "email": user.email
                })

    return Response({"status": "error", "message": "Geçersiz e-posta veya şifre."})

# ---------------------------------------------------------
# ŞİFRE DEĞİŞTİRME
# ---------------------------------------------------------
@api_view(["POST"])
def change_student_password(request):
    email = request.data.get("email")
    old_password = str(request.data.get("old_password") or "")
    new_password = str(request.data.get("new_password") or "")

    ogrenci = Ogrenci.objects.filter(email=email).first()

    if not ogrenci:
        return Response({"status": "error", "message": "Öğrenci bulunamadı"}, status=404)

    if str(ogrenci.sifre).strip() != old_password:
        return Response({"status": "error", "message": "Eski şifre yanlış"}, status=400)

    ogrenci.sifre = new_password
    ogrenci.save()

    return Response({"status": "ok", "message": "Şifre başarıyla değiştirildi"})

# ---------------------------------------------------------
# VIEWSETLER
# ---------------------------------------------------------
class VeliViewSet(viewsets.ModelViewSet):
    queryset = Veli.objects.all()
    serializer_class = VeliSerializer

class OgrenciViewSet(viewsets.ModelViewSet):
    queryset = Ogrenci.objects.all()
    serializer_class = OgrenciSerializer

class OgretmenViewSet(viewsets.ModelViewSet):
    queryset = Ogretmen.objects.all()
    serializer_class = OgretmenSerializer

class DersViewSet(viewsets.ModelViewSet):
    queryset = Ders.objects.all()
    serializer_class = DersSerializer

# ---------------------------------------------------------
# GELİŞİM GETİR
# ---------------------------------------------------------
@csrf_exempt
@api_view(['GET'])
def get_student_progress(request):
    email = request.GET.get('email')

    ogrenci = Ogrenci.objects.filter(email=email).first()
    if not ogrenci:
        return Response({"status": "error", "message": "Öğrenci bulunamadı"}, status=404)

    kayitlar = Gelisim.objects.filter(ogrenci=ogrenci).order_by('-tarih')

    data = []
    for g in kayitlar:
        data.append({
            "id": g.id,
            "konu": g.konu or "",
            "test_adi": g.test_adi or g.konu,
            "tarih": g.tarih.strftime("%d.%m.%Y %H:%M") if g.tarih else "",
            "soru_sayisi": g.soru_sayisi,
            "dogru_sayisi": g.dogru_sayisi,
            "yanlis_sayisi": g.yanlis_sayisi,
            "bos_sayisi": g.bos_sayisi
        })

    return Response({"status": "ok", "data": data})

# ---------------------------------------------------------
# GELİŞİM EKLE  (🔥 TARİH EKLENDİ)
# ---------------------------------------------------------
@csrf_exempt
@api_view(['POST'])
def add_student_progress(request):
    try:
        data = json.loads(request.body.decode('utf-8'))

        email = data.get('email')
        konu = data.get('konu')
        test_adi = data.get('test_adi') or konu

        soru = int(data.get('soru_sayisi', 0))
        dogru = int(data.get('dogru_sayisi', 0))
        yanlis = int(data.get('yanlis_sayisi', 0))
        bos = int(data.get('bos_sayisi', 0))

        ogrenci = Ogrenci.objects.filter(email=email).first()
        if not ogrenci:
            return Response({"status": "error", "message": "Öğrenci bulunamadı"}, status=404)

        if dogru + yanlis + bos > soru:
            return Response({
                "status": "error",
                "message": "Doğru + Yanlış + Boş toplamı soru sayısını geçemez."
            }, 400)

        Gelisim.objects.create(
            ogrenci=ogrenci,
            konu=konu,
            test_adi=test_adi,
            soru_sayisi=soru,
            dogru_sayisi=dogru,
            yanlis_sayisi=yanlis,
            bos_sayisi=bos,
            tarih=timezone.now()   # 🔥 EKLENDİ
        )

        return Response({"status": "ok", "message": "Gelişim kaydedildi."})

    except Exception as e:
        return Response({"status": "error", "message": str(e)}, status=500)

# ---------------------------------------------------------
# GELİŞİM SİL
# ---------------------------------------------------------
@csrf_exempt
@api_view(['POST'])
def delete_student_progress(request):
    progress_id = request.data.get("id")

    kayit = Gelisim.objects.filter(id=progress_id).first()
    if not kayit:
        return Response({"status": "error", "message": "Kayıt bulunamadı"}, 404)

    kayit.delete()
    return Response({"status": "ok"})

# ---------------------------------------------------------
# DERS PROGRAMI
# ---------------------------------------------------------
@api_view(['GET'])
def get_ders_programi(request, email):
    try:
        ogrenci = Ogrenci.objects.get(email=email)
        dersler = Ders.objects.filter(
            ogrenci=ogrenci,
            iptal_mi=False   # ✅ EN KRİTİK SATIR
        )
        serialized = DersSerializer(dersler, many=True)
        return Response({"status": "ok", "ders_programi": serialized.data})
    except Ogrenci.DoesNotExist:
        return Response({"status": "error", "message": "Öğrenci bulunamadı"}, 404)

# ---------------------------------------------------------
# ÇALIŞMA PROGRAMI (StudyPlan)
# ---------------------------------------------------------

@api_view(["POST"])
def create_study_program(request):
    teacher_email = request.data.get("teacher_email")
    student_email = request.data.get("student_email")
    baslik = request.data.get("baslik")
    baslangic = request.data.get("baslangic")  # YYYY-MM-DD
    bitis = request.data.get("bitis")          # YYYY-MM-DD

    # 🆕 PDF OPSİYONLARI
    send_pdf = request.data.get("send_pdf", False)
    send_teacher = request.data.get("send_teacher", False)

    if not all([teacher_email, student_email, baslik, baslangic, bitis]):
        return Response(
            {"status": "error", "message": "Eksik bilgi"},
            status=400
        )

    teacher = Ogretmen.objects.filter(email=teacher_email).first()
    student = Ogrenci.objects.filter(email=student_email).first()

    if not teacher or not student:
        return Response(
            {"status": "error", "message": "Kullanıcı bulunamadı"},
            status=404
        )

    try:
        bas_dt = datetime.strptime(baslangic, "%Y-%m-%d").date()
        bit_dt = datetime.strptime(bitis, "%Y-%m-%d").date()
    except ValueError:
        return Response(
            {"status": "error", "message": "Tarih formatı YYYY-MM-DD olmalı"},
            status=400
        )

    # 📌 PROGRAM OLUŞTUR
    program = StudyProgram.objects.create(
        ogretmen=teacher,
        ogrenci=student,
        baslik=baslik,
        baslangic_tarihi=bas_dt,
        bitis_tarihi=bit_dt,
    )

    # 🔔 ÖĞRENCİ BİLDİRİMİ
    Notification.objects.create(
        target_role="student",
        target_email=student.email,
        student=student,
        title="Yeni Çalışma Programı",
        message=f"{baslik} adlı çalışma programı oluşturuldu.",
        type="study_program",
        redirect_page="/student-study-program"
    )

    # 🔔 VELİ BİLDİRİMİ
    if student.veli:
        Notification.objects.create(
            target_role="parent",
            target_email=student.veli.email,
            student=student,
            title="Yeni Çalışma Programı",
            message=f"{student.isim} için yeni çalışma programı oluşturuldu.",
            type="study_program",
            redirect_page="/parent-child-study"
        )

    # 📄 PDF OLUŞTUR + MAİL GÖNDER (OPSİYONEL)
    if str(send_pdf).lower() == "true":
        try:
            send_study_program_pdf(
                program,
                send_teacher=str(send_teacher).lower() == "true"
            )
        except Exception:
            logger.exception("Çalışma programı PDF'i gönderilemedi. Program ID: %s", program.id)

    return Response({
        "status": "ok",
        "program_id": program.id
    })


@api_view(["GET"])
def get_study_programs(request, student_email):
    student = Ogrenci.objects.filter(email=student_email).first()

    if not student:
        return Response({"status": "error"}, status=404)

    programs = StudyProgram.objects.filter(ogrenci=student).order_by("-created_at")

    data = []
    for p in programs:
        data.append({
            "id": p.id,
            "baslik": p.baslik,
            "baslangic_tarihi": p.baslangic_tarihi,
            "bitis_tarihi": p.bitis_tarihi,
            "aktif": p.aktif,
        })

    return Response(data)

@api_view(["GET"])
def get_study_program_detail(request, program_id):
    program = StudyProgram.objects.filter(id=program_id).first()
    if not program:
        return Response(
            {"status": "error", "message": "Program bulunamadı"},
            status=404
        )

    tasks = StudyPlan.objects.filter(
        program=program
    ).order_by("baslangic_tarihi")

    task_list = []
    for t in tasks:
        task_list.append({
            "id": t.id,
            "konu": t.konu,
            "sure": t.sure,
            "tamamlandi": t.tamamlandi,
            "baslangic": t.baslangic_tarihi,
            "bitis": t.bitis_tarihi,
            "gun": t.gun,
            "task_tipi": t.task_tipi,  # study / homework
        })

    return Response({
        "status": "ok",
        "program": {
            "id": program.id,
            "baslik": program.baslik,
            "baslangic_tarihi": program.baslangic_tarihi,
            "bitis_tarihi": program.bitis_tarihi,
        },
        "tasks": task_list
    })


@api_view(["POST"])
def add_task_to_program(request):
    program_id = request.data.get("program_id")
    konu = request.data.get("konu")
    sure = request.data.get("sure", 0)
    baslangic = request.data.get("baslangic")  # YYYY-MM-DD
    bitis = request.data.get("bitis")          # YYYY-MM-DD
    task_tipi = request.data.get("task_tipi", "study")

    # ✅ DOĞRU VALIDATION
    if program_id is None or konu is None or baslangic is None or bitis is None:
        return Response(
            {"status": "error", "message": "Eksik bilgi"},
            status=400
        )

    program = StudyProgram.objects.filter(id=program_id).first()
    if not program:
        return Response(
            {"status": "error", "message": "Program bulunamadı"},
            status=404
        )

    try:
        bas_dt = datetime.strptime(baslangic, "%Y-%m-%d").date()
        bit_dt = datetime.strptime(bitis, "%Y-%m-%d").date()
    except ValueError:
        return Response(
            {"status": "error", "message": "Tarih formatı YYYY-MM-DD olmalı"},
            status=400
        )

    task = StudyPlan.objects.create(
        program=program,
        ogrenci=program.ogrenci,
        plan_tipi="daily",
        task_tipi=task_tipi,
        baslangic_tarihi=bas_dt,
        bitis_tarihi=bit_dt,
        konu=konu,
        sure=int(sure),   # 0 olabilir ✔
    )

    return Response({
        "status": "ok",
        "task_id": task.id
    })

@api_view(["POST"])
def toggle_program_task(request):
    task_id = request.data.get("task_id")
    student_email = request.data.get("student_email")

    task = StudyPlan.objects.filter(id=task_id).first()
    if not task:
        return Response({"status": "error"}, status=404)

    if task.ogrenci.email != student_email:
        return Response({"status": "error", "message": "Yetkisiz"}, status=403)

    old = task.tamamlandi
    task.tamamlandi = not task.tamamlandi
    task.save()

    if not old and task.tamamlandi:
        ogrenci = task.ogrenci

        if ogrenci.veli:
            Notification.objects.create(
                target_role="parent",
                target_email=ogrenci.veli.email,
                student=ogrenci,
                title="Çalışma Tamamlandı",
                message=f"{ogrenci.isim} görevini tamamladı.",
                type="study_program",
                redirect_page="/parent-child-study"
            )

    return Response({
        "status": "ok",
        "tamamlandi": task.tamamlandi
    })


@api_view(["POST"])
def delete_program_task(request):
    task_id = request.data.get("task_id")

    task = StudyPlan.objects.filter(id=task_id).first()
    if not task:
        return Response({"status": "error"}, status=404)

    task.delete()
    return Response({"status": "ok"})


# ---------------------------------------------------------
# ÖĞRENCİ PROFİLİ
# ---------------------------------------------------------
@api_view(['GET'])
def get_student_profile(request):
    email = request.GET.get("email")

    if not email:
        return Response(
            {"status": "error", "message": "Email gerekli"},
            status=400
        )

    ogrenci = Ogrenci.objects.filter(email=email).first()
    if not ogrenci:
        return Response(
            {"status": "error", "message": "Öğrenci bulunamadı"},
            status=404
        )

    gelisimler = Gelisim.objects.filter(ogrenci=ogrenci)

    return Response({
        "status": "ok",
        "ogrenci": {
            "isim": ogrenci.isim,
            "soyisim": ogrenci.soyisim,
            "email": ogrenci.email,
            "telefon": ogrenci.telefon,
            "sinif": ogrenci.sinif,
        },
        "istatistik": {
            "toplam_test": gelisimler.count(),
            "toplam_soru": sum(g.soru_sayisi for g in gelisimler),
            "toplam_dogru": sum(g.dogru_sayisi for g in gelisimler),
            "toplam_yanlis": sum(g.yanlis_sayisi for g in gelisimler),
            "toplam_bos": sum(g.bos_sayisi for g in gelisimler),
            "tamamlanan_plan": StudyPlan.objects.filter(
                ogrenci=ogrenci, tamamlandi=True
            ).count(),
        }
    })


@api_view(['POST'])
def update_student_phone(request):
    email = request.data.get("email")
    telefon = request.data.get("telefon")

    if not email or not telefon:
        return Response({"status": "error", "message": "Eksik bilgi"}, status=400)

    try:
        ogrenci = Ogrenci.objects.get(email=email)
        ogrenci.telefon = telefon
        ogrenci.save()

        return Response({
            "status": "ok",
            "message": "Telefon güncellendi."
        })

    except Ogrenci.DoesNotExist:
        return Response({"status": "error", "message": "Öğrenci bulunamadı"}, status=404)

@api_view(["POST"])
def change_parent_password(request):
    email = request.data.get("email")
    old_password = request.data.get("old_password")
    new_password = request.data.get("new_password")

    veli = Veli.objects.filter(email=email).first()

    if not veli:
        return Response({"status": "error", "message": "Veli bulunamadı"}, status=404)

    if str(veli.sifre).strip() != str(old_password).strip():
        return Response({"status": "error", "message": "Eski şifre yanlış"}, status=400)

    veli.sifre = new_password
    veli.save()

    return Response({"status": "ok", "message": "Şifre başarıyla değiştirildi"})


@api_view(["GET"])
def get_parent_profile(request, email):
    veli = Veli.objects.filter(email=email).first()
    if not veli:
        return Response({"status": "error", "message": "Veli bulunamadı"}, 404)

    ogrenciler = Ogrenci.objects.filter(veli=veli)
    ogr_list = [{
        "isim": o.isim,
        "soyisim": o.soyisim,
        "email": o.email,
        "sinif": o.sinif
    } for o in ogrenciler]

    return Response({
        "status": "ok",
        "veli": {
            "isim": veli.isim,
            "soyisim": veli.soyisim,
            "email": veli.email,
            "telefon": veli.telefon,
        },
        "ogrenciler": ogr_list
    })

@api_view(['POST'])
def update_parent_phone(request):
    email = request.data.get("email")
    telefon = request.data.get("telefon")

    veli = Veli.objects.filter(email=email).first()
    if not veli:
        return Response({"status": "error", "message": "Veli bulunamadı"}, 404)

    veli.telefon = telefon
    veli.save()

    return Response({"status": "ok", "message": "Telefon güncellendi."})



@api_view(['POST'])
def add_attendance_record(request):
    teacher_email = request.data.get("teacher_email")
    ders_id = request.data.get("ders_id")
    present_raw = request.data.get("present")
    note = request.data.get("note", "")

    if not teacher_email or not ders_id:
        return Response(
            {"status": "error", "message": "teacher_email ve ders_id zorunlu"},
            status=400
        )

    teacher = Ogretmen.objects.filter(email=teacher_email).first()
    ders = Ders.objects.filter(id=ders_id).first()

    if not teacher or not ders:
        return Response(
            {"status": "error", "message": "Öğretmen veya ders bulunamadı"},
            status=404
        )

    if ders.ogretmen != teacher:
        return Response(
            {"status": "error", "message": "Bu ders size ait değil"},
            status=403
        )

    ogrenci = ders.ogrenci

    present = (
        present_raw.lower() == "true"
        if isinstance(present_raw, str)
        else bool(present_raw)
    )

    if AttendanceRecord.objects.filter(ders=ders).exists():
        return Response(
            {"status": "error", "message": "Bu ders için yoklama zaten girilmiş"},
            status=400
        )

    AttendanceRecord.objects.create(
        ders=ders,
        ogrenci=ogrenci,
        present=present,
        note=note
    )

    # 👨‍🎓 ÖĞRENCİ BİLDİRİMİ
    Notification.objects.create(
        target_role="student",
        target_email=ogrenci.email,
        student=ogrenci,
        title="Yoklama Alındı",
        message=(
            "Derste yoklama alındı."
            if present
            else "Derste yoklama alındı: Katılmadınız."
        ),
        type="attendance",
        redirect_page="/student-attendance"
    )

    # 👨‍👩‍👧 VELİ BİLDİRİMİ
    if ogrenci.veli:
        Notification.objects.create(
            target_role="parent",
            target_email=ogrenci.veli.email,
            student=ogrenci,
            title="Yoklama Bilgisi",
            message=(
                f"{ogrenci.isim} derse katıldı."
                if present
                else f"{ogrenci.isim} derse katılmadı."
            ),
            type="attendance",
            redirect_page="/parent-attendance"
        )

    return Response({
        "status": "ok",
        "present": present
    })


@api_view(["GET"])
def student_overview(request):
    email = request.GET.get("email")
    ogrenci = Ogrenci.objects.filter(email=email).first()

    if not ogrenci:
        return Response({"status": "error", "message": "Öğrenci bulunamadı"}, 404)

    return Response({
        "status": "ok",
        "data": build_student_overview(ogrenci)
    })


@api_view(["GET"])
def veli_child_overview(request, ogrenci_id):
    ogrenci = Ogrenci.objects.filter(id=ogrenci_id).first()

    if not ogrenci:
        return Response({"status": "error", "message": "Öğrenci bulunamadı"}, 404)

    return Response({
        "status": "ok",
        "data": build_student_overview(ogrenci)
    })


@api_view(['GET'])
def get_teacher_students(request, email):
    teacher = Ogretmen.objects.filter(email=email).first()
    if not teacher:
        return Response({"status": "error", "message": "Öğretmen bulunamadı"}, 404)

    ogrenciler = Ogrenci.objects.filter(ogretmen=teacher)

    data = [{
        "id": o.id,
        "isim": o.isim,
        "soyisim": o.soyisim,
        "email": o.email,
        "sinif": o.sinif
    } for o in ogrenciler]

    return Response({"status": "ok", "students": data})


@api_view(['GET'])
def get_teacher_program(request, email):
    teacher = Ogretmen.objects.filter(email=email).first()
    if not teacher:
        return Response({"status": "error", "message": "Öğretmen bulunamadı"}, 404)

    dersler = Ders.objects.filter(
    ogretmen=teacher,
    iptal_mi=False
)
    serialized = DersSerializer(dersler, many=True)

    return Response({
        "status": "ok",
        "data": serialized.data
    })




@api_view(["POST"])
def cancel_lesson(request):
    teacher_email = request.data.get("teacher_email")
    ders_id = request.data.get("ders_id")

    if not teacher_email or not ders_id:
        return Response({"status": "error", "message": "Eksik bilgi"}, 400)

    teacher = Ogretmen.objects.filter(email=teacher_email).first()
    ders = Ders.objects.filter(id=ders_id).first()

    if not teacher or not ders:
        return Response({"status": "error", "message": "Öğretmen veya ders bulunamadı"}, 404)

    if ders.ogretmen != teacher:
        return Response({"status": "error", "message": "Bu ders size ait değil"}, 403)

    ders.iptal_mi = True
    ders.save()

    ogrenci = ders.ogrenci

    # 👨‍🎓 ÖĞRENCİ
    Notification.objects.create(
        target_role="student",
        target_email=ogrenci.email,
        student=ogrenci,
        title="Ders İptal Edildi",
        message="Planlanan ders iptal edildi.",
        type="lesson_cancel",
        redirect_page="/student-dashboard"
    )

    # 👨‍👩‍👧 VELİ
    if ogrenci.veli:
        Notification.objects.create(
            target_role="parent",
            target_email=ogrenci.veli.email,
            student=ogrenci,
            title="Ders İptal Edildi",
            message=f"{ogrenci.isim} için planlanan ders iptal edildi.",
            type="lesson_cancel",
            redirect_page="/parent-child-overview"
        )

    return Response({"status": "ok"})

@api_view(["POST"])
def postpone_lesson(request):
    teacher_email = request.data.get("teacher_email")
    ders_id = request.data.get("ders_id")

    yeni_baslangic = request.data.get("baslangic")  # YYYY-MM-DD HH:MM
    yeni_bitis = request.data.get("bitis")          # YYYY-MM-DD HH:MM

    if not teacher_email or not ders_id or not yeni_baslangic or not yeni_bitis:
        return Response(
            {"status": "error", "message": "Eksik bilgi"},
            status=400
        )

    teacher = Ogretmen.objects.filter(email=teacher_email).first()
    ders = Ders.objects.filter(id=ders_id).first()

    if not teacher or not ders:
        return Response({"status": "error"}, status=404)

    if ders.ogretmen != teacher:
        return Response(
            {"status": "error", "message": "Yetkisiz"},
            status=403
        )

    try:
        bas_dt = datetime.strptime(yeni_baslangic, "%Y-%m-%d %H:%M")
        bit_dt = datetime.strptime(yeni_bitis, "%Y-%m-%d %H:%M")
    except ValueError:
        return Response(
            {"status": "error", "message": "Tarih formatı hatalı"},
            status=400
        )

    if bit_dt <= bas_dt:
        return Response(
            {
                "status": "error",
                "message": "Bitiş saati başlangıçtan sonra olmalı"
            },
            status=400
        )

    ders.ertelendi_mi = True
    ders.ertelenen_baslangic = bas_dt
    ders.ertelenen_bitis = bit_dt
    ders.save()

    return Response({"status": "ok"})

# ---------------------------------------------------------
#  ÖĞRETMEN → ÖĞRENCİ + VELİ KAYIT OLUŞTURMA
# ---------------------------------------------------------
import random, string
from django.core.mail import send_mail
from django.conf import settings


def create_random_password(length=8):
    chars = string.ascii_letters + string.digits
    return ''.join(random.choice(chars) for _ in range(length))


@csrf_exempt
@api_view(["POST"])
def teacher_create_student(request):
    try:
        # -----------------------------------------------------
        # 1) GİRİŞ VERİLERİNİ AL
        # -----------------------------------------------------
        teacher_email = request.data.get("teacher_email")
        selected_teacher_email = request.data.get("selected_teacher_email")  # öğrenci bu öğretmene atanacak

        # ÖĞRENCİ
        o_name = request.data.get("ogrenci_isim")
        o_surname = request.data.get("ogrenci_soyisim")
        o_email = request.data.get("ogrenci_email")
        o_sinif = request.data.get("ogrenci_sinif")

        # VELİ
        v_name = request.data.get("veli_isim")
        v_surname = request.data.get("veli_soyisim")
        v_email = request.data.get("veli_email")
        v_phone = request.data.get("veli_telefon", "")

        # -----------------------------------------------------
        # 2) ÖĞRETMEN KONTROLÜ
        # -----------------------------------------------------
        created_by_teacher = Ogretmen.objects.filter(email=teacher_email).first()
        assigned_teacher = Ogretmen.objects.filter(email=selected_teacher_email).first()

        if not created_by_teacher:
            return Response({"status": "error", "message": "Kayıt oluşturan öğretmen bulunamadı."}, 404)

        if not assigned_teacher:
            return Response({"status": "error", "message": "Atanacak öğretmen bulunamadı."}, 404)

        # -----------------------------------------------------
        # 3) ÖN KONTROLLER
        # -----------------------------------------------------
        if Ogrenci.objects.filter(email=o_email).exists():
            return Response({"status": "error", "message": "Bu öğrenci emaili zaten kayıtlı!"})

        if Veli.objects.filter(email=v_email).exists():
            return Response({"status": "error", "message": "Bu veli emaili zaten kayıtlı!"})

        # -----------------------------------------------------
        # 4) ŞİFRELERİ ÜRET
        # -----------------------------------------------------
        ogrenci_sifre = create_random_password()
        veli_sifre = create_random_password()

        # -----------------------------------------------------
        # 5) VELİ KAYDINI OLUŞTUR
        # -----------------------------------------------------
        veli = Veli.objects.create(
            isim=v_name,
            soyisim=v_surname,
            email=v_email,
            sifre=veli_sifre,
            telefon=v_phone
        )

        # -----------------------------------------------------
        # 6) ÖĞRENCİ KAYDINI OLUŞTUR
        # -----------------------------------------------------
        ogrenci = Ogrenci.objects.create(
            isim=o_name,
            soyisim=o_surname,
            email=o_email,
            sifre=ogrenci_sifre,
            sinif=o_sinif,
            veli=veli,
            ogretmen=assigned_teacher
        )

        # -----------------------------------------------------
        # 7) E-MAİL GÖNDER (SMTP AYARLIYSA)
        # -----------------------------------------------------
        try:
            send_mail(
                subject="Dershane Sistemine Kayıt Bilgileri",
                message=(
                    f"Sayın {veli.isim} {veli.soyisim},\n\n"
                    f"Çocuğunuz için dershane sisteminde yeni bir hesap açıldı.\n\n"
                    f"Öğrenci Giriş Bilgileri:\n"
                    f"Email: {ogrenci.email}\n"
                    f"Şifre: {ogrenci_sifre}\n\n"
                    f"Veli Giriş Bilgileri:\n"
                    f"Email: {veli.email}\n"
                    f"Şifre: {veli_sifre}\n\n"
                    "Lütfen giriş yaptıktan sonra şifrenizi değiştiriniz."
                ),
                from_email=settings.DEFAULT_FROM_EMAIL,
                recipient_list=[veli.email],
                fail_silently=True,
            )
        except:
            pass  # Mail gönderilemese bile kayıt tamamlanır

        # -----------------------------------------------------
        # 8) SONUÇ DÖNDÜR
        # -----------------------------------------------------
        return Response({
            "status": "ok",
            "message": "Öğrenci + veli kaydı başarıyla oluşturuldu.",
            "ogrenci_email": ogrenci.email,
            "ogrenci_sifre": ogrenci_sifre,
            "veli_email": veli.email,
            "veli_sifre": veli_sifre,
            "atayan_ogretmen": created_by_teacher.email,
            "atanan_ogretmen": assigned_teacher.email
        })

    except Exception as e:
        return Response({"status": "error", "message": str(e)}, 500)

@api_view(["GET"])
def get_teacher_profile(request, email):
    teacher = Ogretmen.objects.filter(email=email).first()

    if not teacher:
        return Response({"status": "error", "message": "Öğretmen bulunamadı"}, 404)

    ogrenciler = Ogrenci.objects.filter(ogretmen=teacher)
    classes = list(set([o.sinif for o in ogrenciler if o.sinif]))

    return Response({
        "status": "ok",
        "teacher": {
            "isim": teacher.isim,
            "soyisim": teacher.soyisim,
            "email": teacher.email,
            "brans": teacher.brans,
            "telefon": teacher.telefon,
        },
        "classes": classes
    })


@api_view(["POST"])
def change_teacher_password(request):
    email = request.data.get("email")
    old_password = request.data.get("old_password")
    new_password = request.data.get("new_password")

    teacher = Ogretmen.objects.filter(email=email).first()

    if not teacher:
        return Response({"status": "error", "message": "Öğretmen bulunamadı"}, 404)

    if str(teacher.sifre).strip() != str(old_password).strip():
        return Response({"status": "error", "message": "Eski şifre yanlış"}, 400)

    teacher.sifre = new_password
    teacher.save()

    return Response({"status": "ok", "message": "Şifre başarıyla değiştirildi"})


@api_view(["GET"])
def get_notifications(request):
    email = request.GET.get("email")
    role = request.GET.get("role")

    qs = Notification.objects.filter(
        target_email=email,
        target_role=role
    ).order_by("-created_at")

    data = NotificationSerializer(qs, many=True).data
    return Response({"status": "ok", "data": data})

@api_view(["GET"])
def unread_notification_count(request):
    email = request.GET.get("email")
    role = request.GET.get("role")

    count = Notification.objects.filter(
        target_email=email,
        target_role=role,
        is_read=False
    ).count()

    return Response({"count": count})

@api_view(["POST"])
def mark_notification_read(request):
    nid = request.data.get("id")
    email = request.data.get("email")
    role = request.data.get("role")

    if not nid or not email or not role:
        return Response(
            {"status": "error", "message": "Eksik bilgi"},
            400
        )

    n = Notification.objects.filter(id=nid).first()
    if not n:
        return Response({"status": "error"}, 404)

    # 🔐 YETKİ KONTROLÜ
    if n.target_email != email or n.target_role != role:
        return Response(
            {"status": "error", "message": "Yetkisiz işlem"},
            403
        )

    n.is_read = True
    n.save()
    return Response({"status": "ok"})

@csrf_exempt
@api_view(["POST"])
def parent_payment_notify(request):
    try:
        parent_email = request.data.get("parent_email")
        student_email = request.data.get("student_email")
        note = request.data.get("note", "")

        veli = Veli.objects.filter(email=parent_email).first()
        ogrenci = Ogrenci.objects.filter(email=student_email).first()

        if not veli or not ogrenci:
            return Response(
                {"status": "error", "message": "Veli veya öğrenci bulunamadı"},
                404
            )

        # 🔐 OWNERSHIP
        if ogrenci.veli != veli:
            return Response(
                {"status": "error", "message": "Bu öğrenci size ait değil"},
                403
            )

        teacher = ogrenci.ogretmen
        if not teacher:
            return Response(
                {"status": "error", "message": "Öğretmen bulunamadı"},
                404
            )

        # 🛑 SPAM KORUMASI (30 SN)
        recent = Notification.objects.filter(
            target_role="teacher",
            target_email=teacher.email,
            student=ogrenci,
            type="payment",
            created_at__gte=timezone.now() - timedelta(seconds=30)
        ).exists()

        if recent:
            return Response({
                "status": "ok",
                "message": "Ödeme bildirimi zaten gönderildi."
            })

        Notification.objects.create(
            target_role="teacher",
            target_email=teacher.email,
            student=ogrenci,
            title="Ödeme Bildirimi",
            message=f"{ogrenci.isim} için veli ödeme yaptığını bildirdi. {note}",
            type="payment",
            redirect_page="/teacher-notifications"
        )

        return Response({
            "status": "ok",
            "message": "Ödeme bildirimi öğretmene iletildi."
        })

    except Exception as e:
        return Response(
            {"status": "error", "message": str(e)},
            500
        )



@api_view(["GET"])
def get_teachers(request):
    teachers = Ogretmen.objects.all()
    data = [{
        "email": t.email,
        "isim": f"{t.isim} {t.soyisim}",
        "brans": t.brans
    } for t in teachers]

    return Response({"status": "ok", "data": data})


@api_view(["POST"])
def teacher_create_lesson(request):
    teacher_email = request.data.get("teacher_email")
    student_email = request.data.get("student_email")
    ders_adi = request.data.get("ders_adi")
    derslik = request.data.get("derslik")  # 🏫 YENİ

    baslangic = request.data.get("baslangic")  # YYYY-MM-DD HH:MM
    bitis = request.data.get("bitis")          # YYYY-MM-DD HH:MM

    if not teacher_email or not student_email or not ders_adi or not baslangic or not bitis:
        return Response(
            {"status": "error", "message": "Eksik bilgi"},
            status=400
        )

    teacher = Ogretmen.objects.filter(email=teacher_email).first()
    student = Ogrenci.objects.filter(email=student_email).first()

    if not teacher or not student:
        return Response(
            {"status": "error", "message": "Kullanıcı bulunamadı"},
            status=404
        )

    if student.ogretmen != teacher:
        return Response(
            {"status": "error", "message": "Yetkisiz işlem"},
            status=403
        )

    try:
        bas_dt = datetime.strptime(baslangic, "%Y-%m-%d %H:%M")
        bit_dt = datetime.strptime(bitis, "%Y-%m-%d %H:%M")
    except ValueError:
        return Response(
            {"status": "error", "message": "Tarih formatı hatalı"},
            status=400
        )

    if bit_dt <= bas_dt:
        return Response(
            {
                "status": "error",
                "message": "Bitiş saati başlangıçtan sonra olmalı"
            },
            status=400
        )

    lesson = Ders.objects.create(
        ogrenci=student,
        ogretmen=teacher,
        ders_adi=ders_adi,
        derslik=derslik,      # ✅ EKLENDİ
        baslangic=bas_dt,
        bitis=bit_dt
    )

    return Response(
        {
            "status": "ok",
            "lesson_id": lesson.id
        }
    )
@csrf_exempt
@api_view(["POST"])
def teacher_payment_notify_to_parent(request):
    try:
        teacher_email = request.data.get("teacher_email")
        student_email = request.data.get("student_email")
        amount = request.data.get("amount", "")
        note = request.data.get("note", "")

        teacher = Ogretmen.objects.filter(email=teacher_email).first()
        ogrenci = Ogrenci.objects.filter(email=student_email).first()

        if not teacher or not ogrenci:
            return Response({"status": "error", "message": "Öğretmen veya öğrenci bulunamadı"}, 404)

        if ogrenci.ogretmen != teacher:
            return Response({"status": "error", "message": "Bu öğrenci size ait değil"}, 403)

        if not ogrenci.veli:
            return Response({"status": "error", "message": "Veli bulunamadı"}, 400)

        Notification.objects.create(
            target_role="parent",
            target_email=ogrenci.veli.email,
            student=ogrenci,
            title="Ödeme Bilgilendirmesi",
            message=f"{ogrenci.isim} için ödeme bildirimi. Tutar: {amount}₺ {note}",
            type="payment",
            redirect_page="/parent-payment"
        )

        return Response({"status": "ok"})

    except Exception as e:
        return Response({"status": "error", "message": str(e)}, 500)


def build_student_overview(ogrenci):
    # -------------------------------
    # Ders Programı
    # -------------------------------
    dersler = Ders.objects.filter(
    ogrenci=ogrenci,
    iptal_mi=False   # ✅ BURASI DA ŞART
).order_by("baslangic")

    ders_programi = DersSerializer(dersler, many=True).data

    # -------------------------------
    # Çalışma / Ödev Programı
    # -------------------------------
    plans = StudyPlan.objects.filter(
    ogrenci=ogrenci,
    program__isnull=False
).order_by("baslangic_tarihi")

    calisma_programi = [{
        "id": p.id,
        "plan_tipi": p.plan_tipi,
        "task_tipi": p.task_tipi,
        "baslangic_tarihi": p.baslangic_tarihi,
        "bitis_tarihi": p.bitis_tarihi,
        "gun": p.gun,
        "konu": p.konu,
        "sure": p.sure,
        "tamamlandi": p.tamamlandi
    } for p in plans]

    # -------------------------------
    # Gelişim Kayıtları
    # -------------------------------
    gelisimler = Gelisim.objects.filter(ogrenci=ogrenci).order_by("-tarih")

    gelisim_kayitlari = [{
        "id": g.id,
        "konu": g.konu,
        "test_adi": g.test_adi,
        "tarih": g.tarih.strftime("%d.%m.%Y %H:%M") if g.tarih else "",
        "soru_sayisi": g.soru_sayisi,
        "dogru_sayisi": g.dogru_sayisi,
        "yanlis_sayisi": g.yanlis_sayisi,
        "bos_sayisi": g.bos_sayisi
    } for g in gelisimler]

    # -------------------------------
    # Özet İstatistik
    # -------------------------------
    istatistik = {
        "toplam_test": gelisimler.count(),
        "toplam_soru": sum(g.soru_sayisi for g in gelisimler),
        "toplam_dogru": sum(g.dogru_sayisi for g in gelisimler),
        "toplam_yanlis": sum(g.yanlis_sayisi for g in gelisimler),
        "toplam_bos": sum(g.bos_sayisi for g in gelisimler),
        "tamamlanan_plan": plans.filter(tamamlandi=True).count()
    }

    return {
        "ogrenci": {
            "isim": ogrenci.isim,
            "soyisim": ogrenci.soyisim,
            "email": ogrenci.email,
            "sinif": ogrenci.sinif
        },
        "ders_programi": ders_programi,
        "calisma_programi": calisma_programi,
        "gelisim_kayitlari": gelisim_kayitlari,
        "istatistik": istatistik
    }




@api_view(['POST'])
def update_teacher_phone(request):
    email = request.data.get("email")
    telefon = request.data.get("telefon")

    if not email or not telefon:
        return Response({"status": "error", "message": "Eksik bilgi"}, status=400)

    teacher = Ogretmen.objects.filter(email=email).first()
    if not teacher:
        return Response({"status": "error", "message": "Öğretmen bulunamadı"}, status=404)

    teacher.telefon = telefon
    teacher.save()

    return Response({"status": "ok", "message": "Telefon güncellendi."})

@csrf_exempt
@api_view(["POST"])
def create_homework(request):
    try:
        teacher_email = request.data.get("teacher_email")
        lesson_id = request.data.get("lesson_id")

        title = request.data.get("title")
        description = request.data.get("description")

        assigned_date = request.data.get("assigned_date")  # YYYY-MM-DD
        due_date = request.data.get("due_date")            # YYYY-MM-DD

        if not all([teacher_email, lesson_id, title, description, assigned_date, due_date]):
            return Response(
                {"status": "error", "message": "Eksik bilgi"},
                400
            )

        teacher = Ogretmen.objects.filter(email=teacher_email).first()
        lesson = Ders.objects.filter(id=lesson_id).first()

        if not teacher or not lesson:
            return Response({"status": "error"}, 404)

        if lesson.ogretmen != teacher:
            return Response(
                {"status": "error", "message": "Yetkisiz"},
                403
            )

        ogrenci = lesson.ogrenci

        a_date = datetime.strptime(assigned_date, "%Y-%m-%d").date()
        d_date = datetime.strptime(due_date, "%Y-%m-%d").date()

        if d_date < a_date:
            return Response(
                {"status": "error", "message": "Son tarih verilişten önce olamaz"},
                400
            )

        # 🔥 AKTİF ÇALIŞMA PROGRAMINI BUL
        program = StudyProgram.objects.filter(
            ogrenci=ogrenci,
            baslangic_tarihi__lte=d_date,
            bitis_tarihi__gte=a_date,
            aktif=True
        ).first()

        if not program:
            return Response({
                "status": "error",
                "message": "Bu tarihlerde aktif çalışma programı yok"
            }, 400)

        # 📝 ÖDEV KAYDI
        homework = Homework.objects.create(
            teacher=teacher,
            student=ogrenci,
            lesson=lesson,
            title=title,
            description=description,
            assigned_date=a_date,
            due_date=d_date
        )

        # 🔁 ÖDEVİ GÜN GÜN ÇALIŞMA PROGRAMINA YAY
        day = a_date
        while day <= d_date:
            StudyPlan.objects.create(
                program=program,              # ✅ EN ÖNEMLİ SATIR
                ogrenci=ogrenci,
                plan_tipi="daily",
                task_tipi="homework",
                baslangic_tarihi=day,
                bitis_tarihi=day,
                gun=day.strftime("%A"),
                konu=title,
                sure=0
            )
            day += timedelta(days=1)

        # 🔔 ÖĞRENCİ
        Notification.objects.create(
            target_role="student",
            target_email=ogrenci.email,
            student=ogrenci,
            title="Yeni Ödev",
            message=f"{lesson.ders_adi} dersi için yeni ödev verildi.",
            type="homework",
            redirect_page="/student-study-plan"
        )

        # 🔔 VELİ
        if ogrenci.veli:
            Notification.objects.create(
                target_role="parent",
                target_email=ogrenci.veli.email,
                student=ogrenci,
                title="Yeni Ödev",
                message=f"{ogrenci.isim} için yeni ödev verildi.",
                type="homework",
                redirect_page="/parent-child-study"
            )

        return Response({
            "status": "ok",
            "homework_id": homework.id
        })

    except Exception as e:
        return Response(
            {"status": "error", "message": str(e)},
            500
        )


@api_view(["POST"])
def delete_study_program(request):
    pid = request.data.get("program_id")
    StudyProgram.objects.filter(id=pid).delete()
    return Response({"status": "ok"})



@api_view(["POST"])
def email_study_program(request):
    program_id = request.data.get("program_id")
    if not str(program_id).isascii() or not str(program_id).isdigit():
        return Response({"status": "error", "message": "Geçersiz program kimliği"}, status=400)
    program = StudyProgram.objects.filter(
        id=program_id,
        ogretmen__email=request.data.get("teacher_email"),
    ).first()
    if not program:
        return Response({"status": "error", "message": "Program bulunamadı"}, status=404)

    try:
        send_study_program_pdf(program, send_teacher=True)
    except Exception:
        logger.exception("Çalışma programı PDF'i gönderilemedi. Program ID: %s", program.id)
        return Response({"status": "error", "message": "PDF gönderilemedi"}, status=502)
    return Response({"status": "ok"})


def send_study_program_pdf(program, send_teacher=False):
    pdf = BytesIO()

    c = canvas.Canvas(pdf, pagesize=A4)
    width, height = A4

    y = height - 40
    c.setFont("Helvetica-Bold", 16)
    c.drawString(40, y, "ÇALIŞMA PROGRAMI")
    y -= 30

    c.setFont("Helvetica", 11)
    c.drawString(40, y, f"Öğrenci: {program.ogrenci.isim} {program.ogrenci.soyisim}")
    y -= 20
    c.drawString(40, y, f"Öğretmen: {program.ogretmen.isim} {program.ogretmen.soyisim}")
    y -= 20
    c.drawString(40, y, f"Program: {program.baslik}")
    y -= 30

    plans = StudyPlan.objects.filter(program=program).order_by("baslangic_tarihi")

    for p in plans:
        line = f"{p.baslangic_tarihi.strftime('%d.%m.%Y')} - {p.konu}"
        c.drawString(40, y, line)
        y -= 16
        if y < 40:
            c.showPage()
            c.setFont("Helvetica", 11)
            y = height - 40

    c.save()

    # ------------------------
    # MAİL GÖNDER
    # ------------------------
    recipients = [program.ogrenci.email]

    if program.ogrenci.veli:
        recipients.append(program.ogrenci.veli.email)

    if send_teacher:
        recipients.append(program.ogretmen.email)

    email = EmailMessage(
        subject="Çalışma Programı",
        body="Çalışma programı PDF olarak ekte gönderilmiştir.",
        from_email=settings.DEFAULT_FROM_EMAIL,
        to=recipients
    )

    email.attach(f"calisma_programi_{program.id}.pdf", pdf.getvalue(), "application/pdf")
    email.send()
