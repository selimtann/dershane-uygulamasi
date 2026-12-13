import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class StudentStudyPage extends StatefulWidget {
  final String studentEmail;

  const StudentStudyPage({super.key, required this.studentEmail});

  @override
  State<StudentStudyPage> createState() => _StudentStudyPageState();
}

class _StudentStudyPageState extends State<StudentStudyPage> {
  List<dynamic> tasks = [];
  bool loading = true;
  String? programTitle;

  @override
  void initState() {
    super.initState();
    loadStudyTasks();
  }

  // =========================
  // PROGRAM + TASKLERİ YÜKLE
  // =========================
  Future<void> loadStudyTasks() async {
    setState(() => loading = true);

    final programs =
        await ApiService.getStudyPrograms(widget.studentEmail);

    if (programs.isEmpty) {
      tasks = [];
      programTitle = null;
    } else {
      final program = programs.first;
      programTitle = program["baslik"];

      final detail =
          await ApiService.getStudyProgramDetail(program["id"]);

      tasks = detail?["tasks"] ?? [];
    }

    if (!mounted) return;
    setState(() => loading = false);
  }

  // =========================
  // TASK TAMAMLANDI TOGGLE
  // =========================
  Future<void> toggleCheck(int id) async {
    final success = await ApiService.toggleStudyTask(
      taskId: id,
      studentEmail: widget.studentEmail,
    );

    if (success) {
      setState(() {
        final item = tasks.firstWhere((e) => e["id"] == id);
        item["tamamlandi"] = !item["tamamlandi"];
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bir hata oluştu")),
      );
    }
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002366),
      appBar: AppBar(
        backgroundColor: const Color(0xFF002366),
        title: const Text(
          "Çalışma Programım",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : tasks.isEmpty
              ? const Center(
                  child: Text(
                    "Henüz bir çalışma programı yok.",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (programTitle != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            programTitle!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                      Expanded(
                        child: ListView.builder(
                          itemCount: tasks.length,
                          itemBuilder: (_, i) {
                            final t = tasks[i];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    t["task_tipi"] == "homework"
                                        ? Icons.assignment
                                        : Icons.menu_book,
                                    color: t["task_tipi"] == "homework"
                                        ? Colors.redAccent
                                        : Colors.lightBlueAccent,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t["konu"],
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "${t["baslangic"]}",
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Checkbox(
                                    value: t["tamamlandi"] == true,
                                    activeColor: Colors.greenAccent,
                                    checkColor: Colors.black,
                                    onChanged: (_) =>
                                        toggleCheck(t["id"]),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
