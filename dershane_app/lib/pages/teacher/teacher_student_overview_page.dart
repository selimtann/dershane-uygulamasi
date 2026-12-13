import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../shared/ders_programi.dart';
import '../student/student_study_page.dart';
import '../student/student_progress.dart';

class TeacherStudentOverviewPage extends StatelessWidget {
  final String teacherEmail;
  final String studentEmail;
  final String studentName;
  final String sinif;

  const TeacherStudentOverviewPage({
    super.key,
    required this.teacherEmail,
    required this.studentEmail,
    required this.studentName,
    required this.sinif,
  });

  static const Color mainBlue = Color(0xFF002781);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainBlue,
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        title: Text(
          studentName,
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            _infoCard(),
            const SizedBox(height: 20),

            _paymentCard(context),
            const SizedBox(height: 16),

            _navCard(
              title: "Ders Programı",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        DersProgramiPage(studentEmail: studentEmail),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _navCard(
              title: "Çalışma / Ödev Programı",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        StudentStudyPage(studentEmail: studentEmail),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _navCard(
              title: "Gelişim Analizi",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StudentProgressPage(
                      email: studentEmail,
                      onlyView: true,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================== BİLGİ KARTI ==================

  Widget _infoCard() {
    final safeSinif =
        sinif.isEmpty ? "Sınıf belirtilmemiş" : "$sinif. Sınıf";

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            studentName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: mainBlue,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            safeSinif,
            style: const TextStyle(color: mainBlue),
          ),
        ],
      ),
    );
  }

  // ================== NAV CARD ==================

  Widget _navCard({
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                color: mainBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios,
              color: mainBlue,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // ================== ÖDEME ==================

  Widget _paymentCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Ödeme Bilgisi",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: mainBlue,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Bu ay: 5.000 ₺",
            style: TextStyle(color: Colors.black87),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: mainBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => _showPaymentDialog(context),
            child: const Text("Veliye Ödeme Bildir"),
          )
        ],
      ),
    );
  }

  void _showPaymentDialog(BuildContext context) {
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Ödeme Bildirimi"),
        content: TextField(
          controller: noteCtrl,
          decoration: const InputDecoration(
            hintText: "Not (isteğe bağlı)",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              await ApiService.notifyParentPayment(
                studentEmail: studentEmail,
                note: noteCtrl.text,
              );

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Bildirim gönderildi"),
                ),
              );
            },
            child: const Text("Gönder"),
          )
        ],
      ),
    );
  }
}
