import 'package:flutter/material.dart';
import 'student_progress.dart';
import 'student_study_page.dart';
import 'student_profile_page.dart';
import '../shared/ders_programi.dart';
import '../../api/api_service.dart';

class StudentHomePage extends StatefulWidget {
  final String studentEmail;
  final String studentName;

  const StudentHomePage({
    super.key,
    required this.studentEmail,
    required this.studentName,
  });

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  int unreadCount = 0;

  @override
  void initState() {
    super.initState();
    fetchUnreadCount();
  }

  Future<void> fetchUnreadCount() async {
    try {
      final count = await ApiService.getUnreadNotificationCount(
        email: widget.studentEmail,
        role: "student",
      );

      setState(() {
        unreadCount = count;
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002366),

      appBar: AppBar(
        backgroundColor: const Color(0xFF002366),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          "Merhaba, ${widget.studentName}",
          style: const TextStyle(color: Colors.white, fontSize: 22),
        ),
        actions: [

          // -----------------------
          // 🔔 BİLDİRİM ÇANI
          // -----------------------
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white, size: 30),
                onPressed: () async {
                  // Bildirim sayfasına gidilecek (birazdan yapacağız)
                  await Navigator.pushNamed(
                    context,
                    "/student-notifications",
                    arguments: {
                      "email": widget.studentEmail,
                      "role": "student",
                    },
                  );

                  // geri dönünce tekrar sayıyı çek
                  fetchUnreadCount();
                },
              ),

              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      unreadCount > 9 ? "9+" : unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // -----------------------
          // 👤 PROFİL
          // -----------------------
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white, size: 30),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentProfilePage(email: widget.studentEmail),
                ),
              );
            },
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [

            // -----------------------
            // Ders Programı
            // -----------------------
            _homeButton(
              context,
              icon: Icons.calendar_month,
              text: "Ders Programı",
              page: DersProgramiPage(studentEmail: widget.studentEmail),
            ),
            const SizedBox(height: 20),

            // -----------------------
            // Çalışma Programı
            // -----------------------
            _homeButton(
              context,
              icon: Icons.check_circle_outline,
              text: "Çalışma Programı",
              page: StudentStudyPage(studentEmail: widget.studentEmail),
            ),
            const SizedBox(height: 20),

            // -----------------------
            // Gelişim Analizi
            // -----------------------
            _homeButton(
              context,
              icon: Icons.analytics,
              text: "Gelişim Analizi",
              page: StudentProgressPage(email: widget.studentEmail),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------
  // ANA BUTON
  // -------------------------------------------------
  Widget _homeButton(
    BuildContext context, {
    required IconData icon,
    required String text,
    required Widget page,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
        width: double.infinity,
        height: 110,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.20),
              offset: const Offset(0, 4),
              blurRadius: 8,
            )
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 25),
            Icon(icon, size: 45, color: Colors.black87),
            const SizedBox(width: 25),
            Text(
              text,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            )
          ],
        ),
      ),
    );
  }
}
