import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import 'teacher_profile_page.dart';
import 'teacher_students_page.dart';
import 'teacher_program_page.dart';
import 'teacher_study_plan_page.dart';
import 'teacher_create_student_page.dart';

class TeacherDashboardPage extends StatefulWidget {
  final String teacherEmail;
  final String teacherName;

  const TeacherDashboardPage({
    super.key,
    required this.teacherEmail,
    required this.teacherName,
  });

  @override
  State<TeacherDashboardPage> createState() => _TeacherDashboardPageState();
}

class _TeacherDashboardPageState extends State<TeacherDashboardPage> {
  int unreadCount = 0;

  @override
  void initState() {
    super.initState();
    fetchUnreadCount();
  }

  Future<void> fetchUnreadCount() async {
    try {
      final count = await ApiService.getUnreadNotificationCount(
        email: widget.teacherEmail,
        role: "teacher",
      );

      if (!mounted) return;
      setState(() => unreadCount = count);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002781),
      appBar: AppBar(
        backgroundColor: const Color(0xFF002781),
        elevation: 0,
        title: const Text(
          "Merhaba, Öğretmen",
          style: TextStyle(color: Colors.white, fontSize: 22),
        ),
        actions: [
          // 🔔 Bildirimler
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white),
                onPressed: () async {
                  await Navigator.pushNamed(
                    context,
                    "/teacher-notifications",
                    arguments: {"email": widget.teacherEmail},
                  );
                  fetchUnreadCount();
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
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
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // 👤 Profil
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      TeacherProfilePage(email: widget.teacherEmail),
                ),
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _bigMenuCard(
              icon: Icons.calendar_month,
              title: "Ders Programı",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TeacherProgramPage(email: widget.teacherEmail),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            _bigMenuCard(
              icon: Icons.group,
              title: "Öğrencilerim",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TeacherStudentsPage(email: widget.teacherEmail),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            _bigMenuCard(
              icon: Icons.dataset,
              title: "Çalışma Programı",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TeacherStudyPlanPage(email: widget.teacherEmail),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            _bigMenuCard(
              icon: Icons.person_add,
              title: "Yeni Öğrenci Kaydı",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TeacherCreateStudentPage(email: widget.teacherEmail),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _bigMenuCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 20),
            Icon(icon, size: 38, color: const Color(0xFF002781)),
            const SizedBox(width: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                color: Color(0xFF002781),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
