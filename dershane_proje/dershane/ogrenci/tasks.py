from datetime import date, timedelta

from django.conf import settings
from django.core.mail import send_mail

from .models import Odeme


def odeme_hatirlatma():
    today = date.today()
    subjects = {
        today: "Bugün Ödeme Günü",
        today + timedelta(days=3): "Ödeme Hatırlatma - 3 Gün Kaldı",
        today + timedelta(days=7): "Ödeme Hatırlatma - 1 Hafta Kaldı",
    }
    payments = Odeme.objects.filter(
        son_odeme_tarihi__in=subjects,
        durum=Odeme.Durum.ODENMEDI,
        ogrenci__veli__isnull=False,
    ).select_related("ogrenci__veli")

    sent = 0
    for payment in payments:
        student = payment.ogrenci
        due_date = payment.son_odeme_tarihi
        sent += send_mail(
            subject=subjects[due_date],
            message=f"{student} için son ödeme tarihi {due_date:%d.%m.%Y}.",
            from_email=settings.DEFAULT_FROM_EMAIL,
            recipient_list=[student.veli.email],
        )
    return sent
