from rest_framework import serializers
from .models import (
    Veli, Ogrenci, Ogretmen, Ders,Gelisim,
    AttendanceRecord, Notification,StudyProgram, StudyPlan

)

class VeliSerializer(serializers.ModelSerializer):
    class Meta:
        model = Veli
        exclude = ["sifre"]

class OgrenciSerializer(serializers.ModelSerializer):
    class Meta:
        model = Ogrenci
        exclude = ["sifre"]

class OgretmenSerializer(serializers.ModelSerializer):
    class Meta:
        model = Ogretmen
        exclude = ["sifre"]

class DersSerializer(serializers.ModelSerializer):
    # 👤 ÖĞRENCİ
    ogrenci_adi = serializers.CharField(source="ogrenci.isim", read_only=True)
    ogrenci_email = serializers.CharField(source="ogrenci.email", read_only=True)

    # 👨‍🏫 ÖĞRETMEN (isim soyisim)
    ogretmen = serializers.SerializerMethodField()

    # 📅 GÜN (ertelenmişse yeni gün)
    gun = serializers.SerializerMethodField()

    # ⏰ SAAT (ertelenmişse yeni saat)
    saat = serializers.SerializerMethodField()

    class Meta:
        model = Ders
        fields = [
            "id",
            "ders_adi",
            "derslik",

            # 🕒 ORİJİNAL ZAMAN
            "baslangic",
            "bitis",

            # 🔁 ERTELEME
            "ertelendi_mi",
            "ertelenen_baslangic",
            "ertelenen_bitis",

            # 🛑 İPTAL
            "iptal_mi",

            # 👤 ÖĞRENCİ
            "ogrenci_adi",
            "ogrenci_email",

            # 👨‍🏫 + 📅 + ⏰ (UI İÇİN)
            "ogretmen",
            "gun",
            "saat",
        ]

    # ------------------------
    # 👨‍🏫 Öğretmen Adı
    # ------------------------
    def get_ogretmen(self, obj):
        if obj.ogretmen:
            return f"{obj.ogretmen.isim} {obj.ogretmen.soyisim}"
        return "-"

    # ------------------------
    # 📅 Gün (ertelenmişse yeni tarih)
    # ------------------------
    def get_gun(self, obj):
        tarih = (
            obj.ertelenen_baslangic
            if obj.ertelendi_mi and obj.ertelenen_baslangic
            else obj.baslangic
        )

        if not tarih:
            return "-"

        # Türkçe gün ismi istersen burayı da locale ile bağlayabiliriz
        return tarih.strftime("%A")

    # ------------------------
    # ⏰ Saat (ertelenmişse yeni saat)
    # ------------------------
    def get_saat(self, obj):
        baslangic = (
            obj.ertelenen_baslangic
            if obj.ertelendi_mi and obj.ertelenen_baslangic
            else obj.baslangic
        )
        bitis = (
            obj.ertelenen_bitis
            if obj.ertelendi_mi and obj.ertelenen_bitis
            else obj.bitis
        )

        if baslangic and bitis:
            return f"{baslangic.strftime('%H:%M')} - {bitis.strftime('%H:%M')}"

        return "Saat yok"

class GelisimSerializer(serializers.ModelSerializer):
    tarih = serializers.DateTimeField(format="%d.%m.%Y %H:%M", read_only=True)

    class Meta:
        model = Gelisim
        fields = "__all__"

class AttendanceRecordSerializer(serializers.ModelSerializer):
    class Meta:
        model = AttendanceRecord
        fields = "__all__"
        read_only_fields = ["created_at"]

class NotificationSerializer(serializers.ModelSerializer):
    student_name = serializers.SerializerMethodField()
    student_sinif = serializers.SerializerMethodField()

    class Meta:
        model = Notification
        fields = "__all__"

    def get_student_name(self, obj):
        if obj.student:
            return f"{obj.student.isim} {obj.student.soyisim}"
        return None

    def get_student_sinif(self, obj):
        if obj.student:
            return obj.student.sinif
        return None


class StudyPlanSerializer(serializers.ModelSerializer):
    class Meta:
        model = StudyPlan
        fields = [
            "id",
            "program",
            "ogrenci",
            "plan_tipi",
            "task_tipi",
            "baslangic_tarihi",
            "bitis_tarihi",
            "gun",
            "konu",
            "sure",
            "tamamlandi",
            "created_at",
        ]


class StudyProgramDetailSerializer(serializers.ModelSerializer):
    tasks = StudyPlanSerializer(many=True, read_only=True)

    class Meta:
        model = StudyProgram
        fields = [
            "id",
            "baslik",
            "baslangic_tarihi",
            "bitis_tarihi",
            "aktif",
            "tasks",
        ]
