from django.db import models
from django.utils import timezone

# ---------------------------------------------------------
# VELİ
# ---------------------------------------------------------
class Veli(models.Model):
    isim = models.CharField(max_length=50)
    soyisim = models.CharField(max_length=50)
    email = models.EmailField(unique=True)
    sifre = models.CharField(max_length=50)
    telefon = models.CharField(max_length=20, null=True, blank=True)

    class Meta:
        db_table = 'dershane_veli'
        verbose_name = "Veli"
        verbose_name_plural = "Veliler"

    def __str__(self):
        return f"{self.isim} {self.soyisim}"

# ---------------------------------------------------------
# ÖĞRETMEN
# ---------------------------------------------------------
class Ogretmen(models.Model):
    isim = models.CharField(max_length=50)
    soyisim = models.CharField(max_length=50)
    email = models.EmailField(unique=True)
    sifre = models.CharField(max_length=50)
    brans = models.CharField(max_length=50, null=True, blank=True)
    telefon = models.CharField(max_length=20, null=True, blank=True)

    class Meta:
        db_table = 'dershane_ogretmen'
        verbose_name = "Öğretmen"
        verbose_name_plural = "Öğretmenler"

    def __str__(self):
        return f"{self.isim} {self.soyisim}"

# ---------------------------------------------------------
# ÖĞRENCİ
# ---------------------------------------------------------
class Ogrenci(models.Model):
    isim = models.CharField(max_length=50)
    soyisim = models.CharField(max_length=50)
    email = models.EmailField(unique=True)
    sifre = models.CharField(max_length=50)
    telefon = models.CharField(max_length=20, null=True, blank=True)
    sinif = models.CharField(max_length=20, null=True, blank=True)

    veli = models.ForeignKey("Veli", on_delete=models.SET_NULL, null=True, blank=True)
    ogretmen = models.ForeignKey("Ogretmen", on_delete=models.SET_NULL, null=True, blank=True)

    class Meta:
        db_table = 'dershane_ogrenci'
        verbose_name = "Öğrenci"
        verbose_name_plural = "Öğrenciler"

    def __str__(self):
        return f"{self.isim} {self.soyisim}"

# ---------------------------------------------------------
# DERS
# ---------------------------------------------------------
class Ders(models.Model):
    ogrenci = models.ForeignKey(
        "Ogrenci",
        on_delete=models.CASCADE,
        related_name="dersler"
    )
    ogretmen = models.ForeignKey(
        "Ogretmen",
        on_delete=models.CASCADE,
        related_name="dersler"
    )

    ders_adi = models.CharField(max_length=100)

    # 🏫 DERSLİK (YENİ)
    derslik = models.CharField(
        max_length=50,
        null=True,
        blank=True
    )

    # 🔥 BAŞLANGIÇ – BİTİŞ
    baslangic = models.DateTimeField()
    bitis = models.DateTimeField()

    # 🔁 ERTELEME
    ertelendi_mi = models.BooleanField(default=False)
    ertelenen_baslangic = models.DateTimeField(null=True, blank=True)
    ertelenen_bitis = models.DateTimeField(null=True, blank=True)

    # ❌ İPTAL
    iptal_mi = models.BooleanField(default=False)

    durum = models.CharField(max_length=50, default="Planlandı")

    class Meta:
        db_table = "dershane_ders"
        verbose_name = "Ders"
        verbose_name_plural = "Dersler"

    def __str__(self):
        return f"{self.ders_adi} - {self.ogrenci}"

# ---------------------------------------------------------
# GELİŞİM
# ---------------------------------------------------------
class Gelisim(models.Model):
    ogrenci = models.ForeignKey("Ogrenci", on_delete=models.CASCADE, related_name="gelisimler")
    konu = models.CharField(max_length=100)
    test_adi = models.CharField(max_length=100)
    tarih = models.DateTimeField(default=timezone.now)
    soru_sayisi = models.IntegerField(default=0)
    dogru_sayisi = models.IntegerField(default=0)
    yanlis_sayisi = models.IntegerField(default=0)
    bos_sayisi = models.IntegerField(default=0)

    class Meta:
        db_table = 'dershane_gelisim'
        verbose_name = "Gelişim"
        verbose_name_plural = "Gelişimler"

    def __str__(self):
        return f"{self.ogrenci} - {self.konu}"

# ---------------------------------------------------------
# ÇALIŞMA / ÖDEV PLANI
# ---------------------------------------------------------


class StudyProgram(models.Model):
    ogrenci = models.ForeignKey(
        "Ogrenci",
        on_delete=models.CASCADE,
        related_name="study_programs"
    )
    ogretmen = models.ForeignKey(
        "Ogretmen",
        on_delete=models.CASCADE,
        related_name="study_programs"
    )

    baslik = models.CharField(max_length=150)
    baslangic_tarihi = models.DateField()
    bitis_tarihi = models.DateField()

    aktif = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "dershane_studyprogram"
        verbose_name = "Çalışma Programı"
        verbose_name_plural = "Çalışma Programları"

    def is_active(self):
        """
        Tarihi geçmiş program otomatik pasif sayılır
        """
        return self.aktif and self.bitis_tarihi >= timezone.now().date()

    def __str__(self):
        return f"{self.baslik} ({self.ogrenci})"

class StudyPlan(models.Model):
    PLAN_TYPE_CHOICES = [
        ("daily", "Günlük"),
        ("weekly", "Haftalık"),
        ("monthly", "Aylık"),
    ]
    TASK_TYPE_CHOICES = [
        ("study", "Çalışma"),
        ("homework", "Ödev"),
    ]

    program = models.ForeignKey(
        "StudyProgram",
        on_delete=models.CASCADE,
        related_name="tasks",
        null=True,
        blank=True
    )

    ogrenci = models.ForeignKey(
        "Ogrenci",
        on_delete=models.CASCADE,
        related_name="study_plans"
    )

    plan_tipi = models.CharField(
        max_length=10,
        choices=PLAN_TYPE_CHOICES
    )

    task_tipi = models.CharField(
        max_length=10,
        choices=TASK_TYPE_CHOICES
    )

    baslangic_tarihi = models.DateField()
    bitis_tarihi = models.DateField()

    gun = models.CharField(
        max_length=20,
        null=True,
        blank=True
    )

    konu = models.CharField(max_length=255)
    sure = models.PositiveIntegerField(help_text="Dakika")
    tamamlandi = models.BooleanField(default=False)
    created_at = models.DateTimeField(default=timezone.now)

    class Meta:
        db_table = 'dershane_studyplan'
        verbose_name = "Çalışma / Ödev Görevi"
        verbose_name_plural = "Çalışma / Ödev Görevleri"
        unique_together = ("program", "baslangic_tarihi", "konu")

    def __str__(self):
        return f"{self.ogrenci} | {self.konu}"

# ---------------------------------------------------------
# YOKLAMA
# ---------------------------------------------------------
class AttendanceRecord(models.Model):
    ders = models.ForeignKey("Ders", on_delete=models.CASCADE, related_name="attendance_records")
    ogrenci = models.ForeignKey("Ogrenci", on_delete=models.CASCADE, related_name="attendance_records")
    present = models.BooleanField()
    note = models.CharField(max_length=255, blank=True)
    created_at = models.DateTimeField(default=timezone.now)

    class Meta:
        db_table = 'dershane_attendancerecord'
        verbose_name = "Yoklama"
        verbose_name_plural = "Yoklamalar"
        unique_together = ("ders", "ogrenci")

    def __str__(self):
        return f"{self.ogrenci} - {self.ders} - {'Geldi' if self.present else 'Gelmedi'}"

# ---------------------------------------------------------
# BİLDİRİM
# ---------------------------------------------------------
class Notification(models.Model):
    ROLE_CHOICES = [
        ("student", "Öğrenci"),
        ("parent", "Veli"),
        ("teacher", "Öğretmen"),
    ]
    TYPE_CHOICES = [
        ("lesson_program", "Ders Programı"),
        ("study_program", "Çalışma Programı"),
        ("homework", "Ödev"),
        ("payment", "Ödeme"),
        ("attendance", "Devamsızlık"),
    ]

    target_role = models.CharField(max_length=10, choices=ROLE_CHOICES)
    target_email = models.EmailField()
    student = models.ForeignKey("Ogrenci", on_delete=models.CASCADE, null=True, blank=True)
    title = models.CharField(max_length=255)
    message = models.TextField()
    type = models.CharField(max_length=30, choices=TYPE_CHOICES)
    redirect_page = models.CharField(max_length=100, null=True, blank=True)
    is_read = models.BooleanField(default=False)
    created_at = models.DateTimeField(default=timezone.now)

    class Meta:
        db_table = 'dershane_notification'
        verbose_name = "Bildirim"
        verbose_name_plural = "Bildirimler"

    def __str__(self):
        return f"{self.target_role} | {self.type} | {self.target_email}"


# ---------------------------------------------------------
# ÖDEV
# ---------------------------------------------------------

class Homework(models.Model):
    teacher = models.ForeignKey(Ogretmen, on_delete=models.CASCADE)
    student = models.ForeignKey(Ogrenci, on_delete=models.CASCADE)
    lesson = models.ForeignKey(Ders, on_delete=models.CASCADE)

    title = models.CharField(max_length=200)
    description = models.TextField()

    assigned_date = models.DateField()   # verildiği gün (28)
    due_date = models.DateField()        # son gün (31)

    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.title} ({self.student.isim})"


class Duyuru(models.Model):
    baslik = models.CharField("başlık", max_length=200)
    icerik = models.TextField("içerik")
    yayinlandi = models.BooleanField("yayınlandı", default=True)
    olusturulma_tarihi = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = "Genel duyuru"
        verbose_name_plural = "Genel duyurular"
        ordering = ["-olusturulma_tarihi", "-pk"]

    def __str__(self):
        return self.baslik


class Odeme(models.Model):
    class Durum(models.TextChoices):
        ODENMEDI = "odenmedi", "Ödenmedi"
        ODENDI = "odendi", "Ödendi"

    ogrenci = models.ForeignKey(Ogrenci, on_delete=models.CASCADE)
    son_odeme_tarihi = models.DateField(db_index=True)
    durum = models.CharField(max_length=8, choices=Durum.choices, default=Durum.ODENMEDI)

    class Meta:
        verbose_name = "Ödeme"
        verbose_name_plural = "Ödemeler"

    def __str__(self):
        return f"{self.ogrenci} - {self.son_odeme_tarihi}"
