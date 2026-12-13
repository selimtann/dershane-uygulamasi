import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import 'teacher_study_program_create_page.dart';

class TeacherStudyPlanPage extends StatefulWidget {
  final String email;
  const TeacherStudyPlanPage({super.key, required this.email});

  @override
  State<TeacherStudyPlanPage> createState() => _TeacherStudyPlanPageState();
}

class _TeacherStudyPlanPageState extends State<TeacherStudyPlanPage> {
  static const Color mainBlue = Color(0xFF002781);

  List<dynamic> students = [];
  String? selectedStudentEmail;

  List<dynamic> programs = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadTeacherStudents();
  }

  // =========================
  // ÖĞRENCİLER
  // =========================
  Future<void> loadTeacherStudents() async {
    final res = await ApiService.getTeacherStudents(widget.email);
    if (!mounted) return;

    if (res != null && res["status"] == "ok") {
      setState(() => students = res["students"] ?? []);
    }
  }

  // =========================
  // PROGRAMLAR
  // =========================
  Future<void> loadPrograms() async {
    if (selectedStudentEmail == null) return;

    setState(() => loading = true);

    final data =
        await ApiService.getStudyPrograms(selectedStudentEmail!);

    if (!mounted) return;

    setState(() {
      programs = data ?? [];
      loading = false;
    });
  }

  // =========================
  // PROGRAM SİL
  // =========================
  Future<void> deleteProgram(int programId) async {
    final ok = await ApiService.post(
      "/study-program/delete/",
      {"program_id": programId},
    );

    if (ok != null && ok["status"] == "ok") {
      loadPrograms();
    }
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainBlue,
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        title: const Text(
          "Çalışma Programı",
          style: TextStyle(color: Colors.white),
        ),
      ),
      floatingActionButton: selectedStudentEmail == null
          ? null
          : FloatingActionButton(
              backgroundColor: Colors.white,
              foregroundColor: mainBlue,
              child: const Icon(Icons.add),
              onPressed: () async {
                final created = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TeacherStudyProgramCreatePage(
                      teacherEmail: widget.email,
                      studentEmail: selectedStudentEmail!,
                    ),
                  ),
                );

                if (created == true) {
                  loadPrograms();
                }
              },
            ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _studentDropdown(),
            const SizedBox(height: 16),

            Expanded(
              child: selectedStudentEmail == null
                  ? const Center(
                      child: Text(
                        "Öğrenci seçin",
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : loading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        )
                      : programs.isEmpty
                          ? const Center(
                              child: Text(
                                "Henüz çalışma programı yok",
                                style: TextStyle(color: Colors.white70),
                              ),
                            )
                          : _programList(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // WIDGETS
  // =========================

  Widget _studentDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedStudentEmail,
          hint: const Text("Öğrenci Seç"),
          isExpanded: true,
          items: students
              .map<DropdownMenuItem<String>>(
                (s) => DropdownMenuItem<String>(
                  value: s["email"],
                  child: Text("${s["isim"]} ${s["soyisim"]}"),
                ),
              )
              .toList(),
          onChanged: (v) {
            setState(() => selectedStudentEmail = v);
            loadPrograms();
          },
        ),
      ),
    );
  }

  Widget _programList() {
    return ListView.builder(
      itemCount: programs.length,
      itemBuilder: (context, index) {
        final p = programs[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p["baslik"],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: mainBlue,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "${p["baslangic_tarihi"]} - ${p["bitis_tarihi"]}",
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => deleteProgram(p["id"]),
              ),
            ],
          ),
        );
      },
    );
  }
}
