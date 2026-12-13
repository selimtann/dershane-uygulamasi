from datetime import timedelta
import json
from pathlib import Path

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction
from django.test import Client, override_settings
from django.utils import timezone

from ogrenci.models import Ders, Duyuru, Gelisim, Notification, Ogretmen, Ogrenci, StudyPlan, StudyProgram, Veli


DEMO_PASSWORD = "Dershane-Demo!"
DEMO_DOMAIN = "demo.dershane.invalid"


class Command(BaseCommand):
    help = "Ayrı MSSQL demo şemasına sentetik veriler ekler ve isteğe bağlı olarak web verisini çıkarır."

    def add_arguments(self, parser):
        parser.add_argument("--snapshot", type=Path)

    def handle(self, *args, snapshot, **options):
        if not settings.PUBLIC_DEMO or settings.DATABASES["default"]["ENGINE"] != "mssql":
            raise CommandError("Bu komut için ayrı public MSSQL demo ayarlarını kullanın.")
        teacher, parent, student, program = self.seed()
        if snapshot:
            self.export(snapshot, teacher, parent, student, program)
        self.stdout.write("Sentetik dershane verileri hazır.")

    @transaction.atomic
    def seed(self):
        teacher, _ = Ogretmen.objects.update_or_create(
            email=f"ogretmen@{DEMO_DOMAIN}",
            defaults={"isim": "Deniz", "soyisim": "Demo", "brans": "Matematik", "sifre": DEMO_PASSWORD},
        )
        parent, _ = Veli.objects.update_or_create(
            email=f"veli@{DEMO_DOMAIN}",
            defaults={"isim": "Ece", "soyisim": "Demo", "sifre": DEMO_PASSWORD},
        )
        student, _ = Ogrenci.objects.update_or_create(
            email=f"ogrenci@{DEMO_DOMAIN}",
            defaults={
                "isim": "Ekin", "soyisim": "Demo", "sinif": "8",
                "sifre": DEMO_PASSWORD, "veli": parent, "ogretmen": teacher,
            },
        )
        now = timezone.now()
        today = timezone.localdate()
        start = now.replace(hour=11, minute=0, second=0, microsecond=0) + timedelta(days=1)
        Ders.objects.update_or_create(
            ogrenci=student, ogretmen=teacher, ders_adi="Matematik",
            defaults={"derslik": "A-101", "baslangic": start, "bitis": start + timedelta(hours=1)},
        )
        Gelisim.objects.update_or_create(
            ogrenci=student, konu="Kesirler", test_adi="Konu tarama",
            defaults={"tarih": now, "soru_sayisi": 20, "dogru_sayisi": 16, "yanlis_sayisi": 3, "bos_sayisi": 1},
        )
        program, _ = StudyProgram.objects.update_or_create(
            ogrenci=student, ogretmen=teacher, baslik="Haftalık çalışma planı",
            defaults={"baslangic_tarihi": today, "bitis_tarihi": today + timedelta(days=7)},
        )
        for topic, minutes, complete in (("Kesirler · 20 soru", 25, True), ("Problem çözümü", 30, False)):
            StudyPlan.objects.update_or_create(
                program=program, konu=topic,
                defaults={
                    "ogrenci": student, "plan_tipi": "daily", "task_tipi": "study",
                    "baslangic_tarihi": today + timedelta(days=1),
                    "bitis_tarihi": today + timedelta(days=1), "sure": minutes, "tamamlandi": complete,
                },
            )
        Duyuru.objects.update_or_create(
            baslik="Dershane demosuna hoş geldiniz",
            defaults={"icerik": "Öğrenci, veli ve öğretmen ekranlarında örnek ders programını inceleyebilirsiniz."},
        )
        for role, user in (("student", student), ("parent", parent), ("teacher", teacher)):
            Notification.objects.update_or_create(
                target_role=role, target_email=user.email, student=student, title="Yeni çalışma programı",
                defaults={
                    "message": "Ekin Demo için haftalık çalışma planı hazır.",
                    "type": "study_program", "redirect_page": "/student-study" if role == "student" else None,
                },
            )
        return teacher, parent, student, program

    @override_settings(ALLOWED_HOSTS=["testserver"])
    def export(self, output, teacher, parent, student, program):
        client = Client()
        accounts = {}
        for user in (teacher, parent, student):
            response = client.post(
                "/api/login/", {"email": user.email, "password": DEMO_PASSWORD},
                content_type="application/json",
            )
            if response.status_code != 200 or response.json().get("status") != "ok":
                raise CommandError("Demo hesaplarından biri doğrulanamadı.")
            accounts[user.email] = response.json()

        routes = [
            ("/api/general-announcements/", {}),
            ("/api/student/profile/", {"email": student.email}),
            ("/api/gelisim/get_student_progress/", {"email": student.email}),
            (f"/api/ders-programi/{student.email}/", {}),
            (f"/api/parent/profile/{parent.email}/", {}),
            (f"/api/teacher/profile/{teacher.email}/", {}),
            (f"/api/teacher/students/{teacher.email}/", {}),
            (f"/api/teacher/program/{teacher.email}/", {}),
            ("/api/teachers/", {}),
            (f"/api/study-program/list/{student.email}/", {}),
            (f"/api/study-program/detail/{program.pk}/", {}),
        ]
        for role, user in (("student", student), ("parent", parent), ("teacher", teacher)):
            query = {"email": user.email, "role": role}
            routes += [("/api/notifications/", query), ("/api/notifications/unread-count/", query)]

        responses = {}
        for url, query in routes:
            response = client.get(url, query)
            if response.status_code != 200:
                raise CommandError(f"Demo isteği başarısız: {url} HTTP {response.status_code}")
            suffix = "&".join(f"{key}={value}" for key, value in sorted(query.items()))
            responses[f"{url}?{suffix}" if suffix else url] = response.json()
        output.write_text(json.dumps({"accounts": accounts, "responses": responses}, ensure_ascii=False), encoding="utf-8")
