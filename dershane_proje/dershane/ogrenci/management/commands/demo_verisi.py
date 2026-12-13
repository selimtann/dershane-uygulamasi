from secrets import token_urlsafe

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction

from ogrenci.models import Ogretmen, Ogrenci, Veli


class Command(BaseCommand):
    help = "Yerel geliştirme için öğretmen, öğrenci ve veli hesapları oluşturur."

    @transaction.atomic
    def handle(self, *args, **options):
        if not settings.DEBUG:
            raise CommandError("Demo hesapları yalnızca geliştirme ayarlarıyla oluşturulur.")

        password = token_urlsafe(12)
        teacher, teacher_created = Ogretmen.objects.get_or_create(
            email="ogretmen@dershane.invalid",
            defaults={"isim": "Deniz", "soyisim": "Demo", "sifre": password},
        )
        parent, parent_created = Veli.objects.get_or_create(
            email="veli@dershane.invalid",
            defaults={"isim": "Ece", "soyisim": "Demo", "sifre": password},
        )
        student, student_created = Ogrenci.objects.get_or_create(
            email="ogrenci@dershane.invalid",
            defaults={
                "isim": "Ekin",
                "soyisim": "Demo",
                "sinif": "8",
                "sifre": password,
                "ogretmen": teacher,
                "veli": parent,
            },
        )
        for user, created in ((teacher, teacher_created), (parent, parent_created), (student, student_created)):
            if created:
                self.stdout.write(f"{user.email}  {password}")
            else:
                self.stdout.write(f"{user.email} zaten var. Şifresi korundu.")
