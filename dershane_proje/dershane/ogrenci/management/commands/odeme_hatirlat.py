from django.core.management.base import BaseCommand

from ogrenci.tasks import odeme_hatirlatma


class Command(BaseCommand):
    help = "Bugün, 3 gün veya 7 gün sonra vadesi gelen ödenmemiş kayıtları bildirir."

    def handle(self, *args, **options):
        sent = odeme_hatirlatma()
        self.stdout.write(f"İşlenen hatırlatma e-postası: {sent}")
