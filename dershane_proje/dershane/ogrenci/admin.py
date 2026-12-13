from django.contrib import admin
from .models import (
    Veli, Ogrenci, Ogretmen, Ders,
    Gelisim, StudyPlan, AttendanceRecord, Notification, Duyuru, Odeme,
)

# Üst başlıklar (hocaya sunumda daha şık durur)
admin.site.site_header = "Dershane Sistemi Yönetim Paneli"
admin.site.site_title = "Dershane Admin"
admin.site.index_title = "Kontrol Merkezi"


@admin.register(Duyuru)
class DuyuruAdmin(admin.ModelAdmin):
    list_display = ("baslik", "yayinlandi", "olusturulma_tarihi")
    list_filter = ("yayinlandi",)
    search_fields = ("baslik", "icerik")


@admin.register(Odeme)
class OdemeAdmin(admin.ModelAdmin):
    list_display = ("ogrenci", "son_odeme_tarihi", "durum")
    list_filter = ("durum",)
    list_select_related = ("ogrenci",)
    search_fields = ("ogrenci__isim", "ogrenci__soyisim", "ogrenci__email")


@admin.register(Veli)
class VeliAdmin(admin.ModelAdmin):
    list_display = ("isim", "soyisim", "email", "telefon")
    search_fields = ("isim", "soyisim", "email")
    list_filter = ("isim",)


@admin.register(Ogretmen)
class OgretmenAdmin(admin.ModelAdmin):
    list_display = ("isim", "soyisim", "email", "brans", "telefon")
    search_fields = ("isim", "soyisim", "email", "brans")
    list_filter = ("brans",)


@admin.register(Ogrenci)
class OgrenciAdmin(admin.ModelAdmin):
    list_display = ("isim", "soyisim", "email", "sinif", "ogretmen", "veli")
    search_fields = ("isim", "soyisim", "email", "sinif", "ogretmen__email", "veli__email")
    list_filter = ("sinif", "ogretmen")
    list_select_related = ("ogretmen", "veli")


@admin.register(Ders)
class DersAdmin(admin.ModelAdmin):
    list_display = (
        "ders_adi",
        "baslangic",
        "bitis",
        "ogrenci",
        "ogretmen",
        "durum",
        "ertelendi_mi",
        "iptal_mi",
    )
    search_fields = (
        "ders_adi",
        "ogrenci__isim",
        "ogrenci__soyisim",
        "ogretmen__isim",
        "ogretmen__soyisim",
    )
    list_filter = ("durum", "ertelendi_mi", "iptal_mi")
    date_hierarchy = "baslangic"
    list_select_related = ("ogrenci", "ogretmen")

@admin.register(Gelisim)
class GelisimAdmin(admin.ModelAdmin):
    list_display = ("ogrenci", "konu", "test_adi", "tarih", "soru_sayisi", "dogru_sayisi", "yanlis_sayisi", "bos_sayisi")
    search_fields = ("ogrenci__isim", "ogrenci__soyisim", "konu", "test_adi")
    list_filter = ("konu",)
    date_hierarchy = "tarih"
    list_select_related = ("ogrenci",)


@admin.register(StudyPlan)
class StudyPlanAdmin(admin.ModelAdmin):
    list_display = ("ogrenci", "task_tipi", "plan_tipi", "baslangic_tarihi", "bitis_tarihi", "gun", "konu", "sure", "tamamlandi")
    search_fields = ("ogrenci__isim", "ogrenci__soyisim", "konu")
    list_filter = ("task_tipi", "plan_tipi", "tamamlandi", "gun")
    list_select_related = ("ogrenci",)


@admin.register(AttendanceRecord)
class AttendanceRecordAdmin(admin.ModelAdmin):
    list_display = ("ders", "ogrenci", "present", "created_at")
    search_fields = ("ogrenci__isim", "ogrenci__soyisim", "ders__ders_adi")
    list_filter = ("present",)
    date_hierarchy = "created_at"
    list_select_related = ("ogrenci", "ders")


@admin.register(Notification)
class NotificationAdmin(admin.ModelAdmin):
    list_display = ("target_role", "target_email", "type", "title", "is_read", "created_at")
    search_fields = ("target_email", "title", "message")
    list_filter = ("target_role", "type", "is_read")
    date_hierarchy = "created_at"
    list_select_related = ("student",)
