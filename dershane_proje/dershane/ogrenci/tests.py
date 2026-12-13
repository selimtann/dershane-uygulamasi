from datetime import date, timedelta
from io import StringIO

from django.core import mail
from django.core.management import call_command
from django.test import TestCase, override_settings

from ogrenci.models import Duyuru, Odeme, Ogretmen, Ogrenci, Veli


class DershaneApiTests(TestCase):
    @classmethod
    def setUpTestData(cls):
        cls.teacher = Ogretmen.objects.create(
            email="teacher@example.invalid", isim="Deniz", soyisim="Test", sifre="test-teacher",
        )
        cls.parent = Veli.objects.create(
            email="parent@example.invalid", isim="Ece", soyisim="Test", sifre="test-parent",
        )
        cls.student = Ogrenci.objects.create(
            email="student@example.invalid", isim="Ekin", soyisim="Test", sifre="test-student",
            ogretmen=cls.teacher, veli=cls.parent,
        )

    def post(self, endpoint, payload, status_code=200):
        response = self.client.post(f"/api/{endpoint}/", payload, content_type="application/json")
        self.assertEqual(response.status_code, status_code)
        return response.json()

    def test_three_account_types_can_sign_in(self):
        accounts = [(self.teacher, "ogretmen"), (self.parent, "veli"), (self.student, "ogrenci")]
        for user, role in accounts:
            with self.subTest(role=role):
                response = self.post("login", {"email": user.email, "password": user.sifre})
                self.assertEqual(response["status"], "ok")
                self.assertEqual(response["role"], role)
                self.assertNotIn("sifre", response)

        response = self.post("login", {"email": self.student.email, "password": "wrong"})
        self.assertEqual(response["status"], "error")

    @override_settings(CORS_ALLOWED_ORIGINS=["http://127.0.0.1:8080"])
    def test_web_cors_and_published_announcements(self):
        Duyuru.objects.create(baslik="Yayın", icerik="Görünür")
        Duyuru.objects.create(baslik="Taslak", icerik="Gizli", yayinlandi=False)
        response = self.client.get("/api/general-announcements/", headers={
            "origin": "http://127.0.0.1:8080",
        })
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.headers["access-control-allow-origin"], "http://127.0.0.1:8080")
        self.assertEqual([item["baslik"] for item in response.json()["data"]], ["Yayın"])

    def test_teacher_can_create_a_study_program_and_email_its_pdf(self):
        today = date.today().isoformat()
        program = self.post("study-program/create", {
            "teacher_email": self.teacher.email,
            "student_email": self.student.email,
            "baslik": "Matematik programı",
            "baslangic": today,
            "bitis": today,
        })
        program_id = program["program_id"]
        self.post("study-program/task/add", {
            "program_id": program_id, "konu": "Matematik", "baslangic": today, "bitis": today,
        })
        response = self.post("study-program/email", {
            "program_id": program_id,
            "teacher_email": self.teacher.email,
        })
        self.assertEqual(response["status"], "ok")
        self.assertEqual(len(mail.outbox), 1)
        self.assertEqual(set(mail.outbox[0].to), {self.teacher.email, self.parent.email, self.student.email})
        self.assertEqual(mail.outbox[0].attachments[0].mimetype, "application/pdf")
        self.assertTrue(mail.outbox[0].attachments[0].content.startswith(b"%PDF"))

    def test_payment_reminders_include_only_due_unpaid_items(self):
        today = date.today()
        for days in (0, 1, 3, 7):
            Odeme.objects.create(ogrenci=self.student, son_odeme_tarihi=today + timedelta(days=days))
        Odeme.objects.create(
            ogrenci=self.student, son_odeme_tarihi=today, durum=Odeme.Durum.ODENDI,
        )
        call_command("odeme_hatirlat", stdout=StringIO())
        self.assertEqual(len(mail.outbox), 3)
        self.assertTrue(all(message.to == [self.parent.email] for message in mail.outbox))

    @override_settings(ROOT_URLCONF="dershane.demo_urls")
    def test_public_demo_exposes_reads_and_sign_in_without_mutation_routes(self):
        self.assertEqual(self.client.get("/health/").status_code, 200)
        login = self.post("login", {"email": self.student.email, "password": self.student.sifre})
        self.assertEqual(login["role"], "ogrenci")
        self.assertEqual(self.client.get("/api/student/profile/", {"email": self.student.email}).status_code, 200)
        for endpoint in ("student/change-password", "study-program/create", "parent/payment-notify"):
            with self.subTest(endpoint=endpoint):
                self.assertEqual(self.client.post(f"/api/{endpoint}/").status_code, 404)
        self.assertEqual(self.client.get("/admin/").status_code, 404)
