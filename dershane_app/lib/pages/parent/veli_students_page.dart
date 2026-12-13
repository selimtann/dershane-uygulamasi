import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../shared/ders_programi.dart';
import '../student/student_study_page.dart';
import '../student/student_progress.dart';

class VeliStudentsPage extends StatefulWidget {
  final String veliEmail;
  final String veliIsim;

  const VeliStudentsPage({
    super.key,
    required this.veliEmail,
    required this.veliIsim,
  });

  @override
  State<VeliStudentsPage> createState() => _VeliStudentsPageState();
}

class _VeliStudentsPageState extends State<VeliStudentsPage> {
  List<dynamic> students = [];
  bool loading = true;

  static const Color mainBlue = Color(0xFF002781);

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    final data = await ApiService.getParentProfile(widget.veliEmail);

    if (data != null && data["status"] == "ok") {
      setState(() {
        students = data["ogrenciler"];
        loading = false;
      });
    } else {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool tekCocuk = students.length == 1;

    return Scaffold(
      backgroundColor: mainBlue,
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        title: const Text(
          "Çocuğum",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Üst başlık
              Text(
                "Merhaba, ${widget.veliIsim}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              // Çocuğum / Çocuklarım
              Text(
                tekCocuk ? "Çocuğum" : "Çocuklarım",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 25),

              loading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : Expanded(
                      child: ListView.builder(
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final s = students[index];

                          return _buildStudentCard(
                            name: "${s['isim']} ${s['soyisim']}",
                            sinif: s["sinif"] ?? "",
                            email: s["email"],
                          );
                        },
                      ),
                    ),
            ],
          ),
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
                  builder: (_) => DersProgramiPage(studentEmail: email),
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
                  builder: (_) => StudentStudyPage(studentEmail: email),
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
                  builder: (_) =>
                      StudentProgressPage(email: email, onlyView: true),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _miniButton({required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF002781),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}
