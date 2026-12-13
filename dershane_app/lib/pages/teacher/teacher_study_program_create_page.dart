import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import 'package:flutter/services.dart';

class TeacherStudyProgramCreatePage extends StatefulWidget {
  final String teacherEmail;
  final String studentEmail;

  const TeacherStudyProgramCreatePage({
    super.key,
    required this.teacherEmail,
    required this.studentEmail,
  });

  @override
  State<TeacherStudyProgramCreatePage> createState() =>
      _TeacherStudyProgramCreatePageState();
}

class _TeacherStudyProgramCreatePageState
    extends State<TeacherStudyProgramCreatePage> {
  static const Color mainBlue = Color(0xFF002781);

  // ================= PROGRAM =================
  final TextEditingController titleCtrl = TextEditingController();
  DateTime? programStart;
  DateTime? programEnd;
  bool saving = false;

  // 🆕 MAIL OPSİYONU
  bool sendMail = false;

  // ================= DAY TASKS =================
  final Map<DateTime, List<_DayTask>> dayTasks = {};

  // ================= DATE PICKER =================
  Future<DateTime?> pickDate(DateTime initial) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2023),
      lastDate: DateTime(2035),
    );
  }

  // ================= GENERATE DAYS =================
  void _generateDays() {
    if (programStart == null || programEnd == null) return;

    dayTasks.clear();
    DateTime d = programStart!;

    while (!d.isAfter(programEnd!)) {
      dayTasks[d] = [];
      d = d.add(const Duration(days: 1));
    }

    setState(() {});
  }

  // ================= SAVE =================
  Future<void> saveProgram() async {
    if (titleCtrl.text.isEmpty ||
        programStart == null ||
        programEnd == null) {
      _snack("Program bilgileri eksik");
      return;
    }

    setState(() => saving = true);

    final programRes = await ApiService.post("/study-program/create/", {
      "teacher_email": widget.teacherEmail,
      "student_email": widget.studentEmail,
      "baslik": titleCtrl.text,

      // ✅ BACKEND İÇİN DOĞRU FORMAT
      "baslangic": _fmtApiDate(programStart!),
      "bitis": _fmtApiDate(programEnd!),

    });

    if (!mounted) return;
    if (programRes == null || programRes["status"] != "ok") {
      _snack("Program oluşturulamadı");
      setState(() => saving = false);
      return;
    }

    final int programId = programRes["program_id"];

    for (final entry in dayTasks.entries) {
      for (final task in entry.value) {
        final ok = await ApiService.addTaskToStudyProgram(
          programId: programId,
          konu: task.text,

          // ✅ TASK TARİHLERİ DE BACKEND FORMATINDA
          baslangic: _fmtApiDate(entry.key),
          bitis: _fmtApiDate(entry.key),
          sure: 0,
        );

        if (!mounted) return;
        if (!ok) {
          _snack("Görev kaydedilirken hata oluştu");
          setState(() => saving = false);
          return;
        }
      }
    }

    if (sendMail) {
      final result = await ApiService.post("/study-program/email/", {
        "program_id": programId,
        "teacher_email": widget.teacherEmail,
      });
      if (!mounted) return;
      if (result == null || result["status"] != "ok") {
        _snack("Program kaydedildi, PDF e-postası gönderilemedi.");
      }
    }
    Navigator.pop(context, true);
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarColor: Colors.transparent,
      ),
    );

    return Scaffold(
      backgroundColor: mainBlue,
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Çalışma Programı",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _input(titleCtrl, "Program Başlığı"),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _dateBtn(
                    programStart == null
                        ? "Başlangıç"
                        : _fmtDate(programStart!),
                    () async {
                      final d = await pickDate(DateTime.now());
                      if (d != null) {
                        setState(() {
                          programStart = d;
                          programEnd = null;
                          dayTasks.clear();
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _dateBtn(
                    programEnd == null ? "Bitiş" : _fmtDate(programEnd!),
                    programStart == null
                        ? null
                        : () async {
                            final d = await pickDate(programStart!);
                            if (d != null) {
                              programEnd = d;
                              _generateDays();
                            }
                          },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 🆕 MAIL CHECKBOX
            CheckboxListTile(
              value: sendMail,
              onChanged: (v) => setState(() => sendMail = v ?? false),
              activeColor: Colors.white,
              checkColor: mainBlue,
              title: const Text(
                "Çalışma programı PDF olarak mail atılsın",
                style: TextStyle(color: Colors.white),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),

            const SizedBox(height: 8),

            Expanded(
              child: ListView(
                children: dayTasks.keys.map(_dayCard).toList(),
              ),
            ),

            _mainButton(
              saving ? "Kaydediliyor..." : "Programı Kaydet",
              saving ? null : saveProgram,
            ),
          ],
        ),
      ),
    );
  }

  // ================= DAY CARD =================
  Widget _dayCard(DateTime day) {
    final tasks = dayTasks[day]!;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          _fmtDate(day),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text("Bu gün için görev eklenmedi"),
            ),
          ...tasks.map(
            (t) => ListTile(
              leading: const Icon(Icons.circle_outlined),
              title: Text(t.text),
            ),
          ),
          TextButton.icon(
            icon: const Icon(Icons.add),
            label: const Text("Görev Ekle"),
            onPressed: () async {
              final task = await _addTaskDialog();
              if (task != null) {
                setState(() => tasks.add(task));
              }
            },
          ),
        ],
      ),
    );
  }

  // ================= TASK DIALOG =================
  Future<_DayTask?> _addTaskDialog() async {
    final ctrl = TextEditingController();

    return showDialog<_DayTask>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Günlük Görev"),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: "Örn: Matematik – Problemler",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.isNotEmpty) {
                Navigator.pop(context, _DayTask(ctrl.text));
              }
            },
            child: const Text("Ekle"),
          ),
        ],
      ),
    );
  }

  // ================= HELPERS =================
  Widget _input(TextEditingController c, String h) => TextField(
        controller: c,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: h,
          hintStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
          ),
        ),
      );

  Widget _dateBtn(String t, VoidCallback? onTap) => ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: mainBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: onTap,
        child: Text(t),
      );

  Widget _mainButton(String t, VoidCallback? onTap) => SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: mainBlue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          onPressed: onTap,
          child: Text(t),
        ),
      );

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m)),
      );

  // 🟦 UI GÖSTERİM FORMAT
  String _fmtDate(DateTime d) =>
      "${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}";

  // 🟩 BACKEND FORMAT (YYYY-MM-DD)
  String _fmtApiDate(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
}

// ================= TASK MODEL =================
class _DayTask {
  final String text;
  _DayTask(this.text);
}
