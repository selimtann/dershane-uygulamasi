import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../shared/ders_programi.dart';
import '../student/student_study_page.dart';
import '../student/student_progress.dart';

class TeacherStudentsPage extends StatefulWidget {
  final String email; // teacher email

  const TeacherStudentsPage({super.key, required this.email});

  @override
  State<TeacherStudentsPage> createState() => _TeacherStudentsPageState();
}

class _TeacherStudentsPageState extends State<TeacherStudentsPage> {
  List<dynamic> students = [];
  bool loading = true;

  static const Color mainBlue = Color(0xFF002781);

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    final res = await ApiService.getTeacherStudents(widget.email);

    if (!mounted) return;

    if (res != null && res["status"] == "ok") {
      setState(() {
        students = res["students"] ?? [];
        loading = false;
      });
    } else {
      setState(() {
        students = [];
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainBlue,
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        title: const Text(
          "Öğrencilerim",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : students.isEmpty
              ? const Center(
                  child: Text(
                    "Henüz öğrenci bulunmuyor.",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 25,
                  ),
                  child: ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final s = students[index];
                      return _buildStudentCard(
                        name: "${s['isim']} ${s['soyisim']}",
                        sinif: s["sinif"] ?? "Sınıf belirtilmemiş",
                        email: s["email"],
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildStudentCard({
    required String name,
    required String sinif,
    required String email,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Öğrenci adı + sınıf
          Text(
            "$name – $sinif",
            style: const TextStyle(
              fontSize: 20,
              color: Color(0xFF002781),
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 18),

          // === Ders Programı ===
          _miniButton(
            title: "Ders Programı",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      DersProgramiPage(studentEmail: email),
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          // === Çalışma Programı ===
          _miniButton(
            title: "Çalışma Programı",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      StudentStudyPage(studentEmail: email),
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          // === Gelişim Analizi ===
          _miniButton(
            title: "Gelişim Analizi",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentProgressPage(
                    email: email,
                    onlyView: true,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _miniButton({
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: mainBlue,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
