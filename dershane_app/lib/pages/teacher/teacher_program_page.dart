import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import '../../api/api_service.dart';
import 'homework_create_page.dart';

class TeacherProgramPage extends StatefulWidget {
  final String email;
  const TeacherProgramPage({super.key, required this.email});

  @override
  State<TeacherProgramPage> createState() => _TeacherProgramPageState();
}

class _TeacherProgramPageState extends State<TeacherProgramPage> {
  List allLessons = [];
  List lessons = [];
  List students = [];
  bool loading = true;

  DateTime selectedDay = DateTime.now();
  DateTime weekStart = DateTime.now();

  @override
  void initState() {
    super.initState();
    selectedDay = DateTime.now();
    weekStart = _startOfWeek(DateTime.now());
    loadAll();
  }

  DateTime _startOfWeek(DateTime d) =>
      d.subtract(Duration(days: d.weekday - 1));

  Future<void> loadAll() async {
    try {
      final program = await ApiService.getTeacherProgram(widget.email);
      final studentRes = await ApiService.getTeacherStudents(widget.email);

      if (!mounted) return;

      allLessons = (program?["data"] ?? [])
          .where((d) => d["iptal_mi"] != true)
          .toList();

      students = studentRes?["students"] ?? [];

      _filterLessonsByDay(selectedDay);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _filterLessonsByDay(DateTime day) {
    setState(() {
      lessons = allLessons.where((d) {
        final baslangicStr =
            d["ertelendi_mi"] == true && d["ertelenen_baslangic"] != null
                ? d["ertelenen_baslangic"]
                : d["baslangic"];

        final dt = DateTime.parse(baslangicStr);
        return DateUtils.isSameDay(dt, day);
      }).toList();
    });
  }

  String getOgrenciAdi(dynamic d) {
    if (d["ogrenci_adi"] != null) return d["ogrenci_adi"];
    if (d["ogrenci"]?["isim"] != null) return d["ogrenci"]["isim"];
    return "Öğrenci";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002781),
      appBar: AppBar(
        backgroundColor: const Color(0xFF002781),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Ders Programım",
          style: TextStyle(color: Colors.white),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addLesson,
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Color(0xFF002781)),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : Column(
              children: [
                _weekCalendar(),
                Expanded(
                  child: lessons.isEmpty
                      ? const Center(
                          child: Text(
                            "Bu gün için ders yok",
                            style: TextStyle(color: Colors.white70),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: lessons.length,
                          itemBuilder: (_, i) => lessonCard(lessons[i]),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _weekCalendar() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: Colors.white),
              onPressed: () {
                setState(() {
                  weekStart = weekStart.subtract(const Duration(days: 7));
                });
              },
            ),
            Text(
              "${DateFormat("dd MMM", "tr").format(weekStart)} - "
              "${DateFormat("dd MMM", "tr").format(weekStart.add(const Duration(days: 6)))}",
              style: const TextStyle(color: Colors.white),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: Colors.white),
              onPressed: () {
                setState(() {
                  weekStart = weekStart.add(const Duration(days: 7));
                });
              },
            ),
          ],
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemBuilder: (_, i) {
              final day = weekStart.add(Duration(days: i));
              final selected = DateUtils.isSameDay(day, selectedDay);
              final today = DateUtils.isSameDay(day, DateTime.now());

              return GestureDetector(
                onTap: () {
                  setState(() => selectedDay = day);
                  _filterLessonsByDay(day);
                },
                child: Container(
                  width: 70,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : Colors.white24,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat("EEE", "tr").format(day),
                        style: TextStyle(
                          color: selected
                              ? const Color(0xFF002781)
                              : Colors.white,
                        ),
                      ),
                      Text(
                        "${day.day}",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: selected
                              ? const Color(0xFF002781)
                              : Colors.white,
                        ),
                      ),
                      if (today)
                        const Text(
                          "Bugün",
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget lessonCard(dynamic d) {
    final baslangicStr =
        d["ertelendi_mi"] == true && d["ertelenen_baslangic"] != null
            ? d["ertelenen_baslangic"]
            : d["baslangic"];

    final bitisStr =
        d["ertelendi_mi"] == true && d["ertelenen_bitis"] != null
            ? d["ertelenen_bitis"]
            : d["bitis"];

    final baslangic = DateTime.parse(baslangicStr);
    final bitis = DateTime.parse(bitisStr);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${DateFormat("HH:mm").format(baslangic)} - ${DateFormat("HH:mm").format(bitis)}",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF002781),
            ),
          ),
          const SizedBox(height: 6),
          Text(d["ders_adi"]),
          Text(
            getOgrenciAdi(d),
            style: const TextStyle(color: Colors.black54),
          ),
          if (d["derslik"] != null && d["derslik"].toString().isNotEmpty)
            Text(
                "Derslik: ${d["derslik"]}",
                 style: const TextStyle(color: Colors.black54),
                ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _actionBtn("Yoklama", Icons.check, () async {
                await ApiService.addAttendance(
                  teacherEmail: widget.email,
                  dersId: d["id"],
                  present: true,
                );
              }),
              _actionBtn(
                "Ödev",
                Icons.assignment,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HomeworkCreatePage(
                        lesson: d,
                        teacherEmail: widget.email,
                      ),
                    ),
                  );
                },
              ),
              _actionBtn(
                "Ertele",
                Icons.schedule,
                () => _postponeLesson(d, baslangic, bitis),
              ),
              _actionBtn(
                "İptal",
                Icons.cancel,
                () async {
                  await ApiService.cancelLesson(
                    teacherEmail: widget.email,
                    dersId: d["id"],
                  );
                  loadAll();
                },
                danger: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===================== YENİ ERTELE =====================
  Future<void> _postponeLesson(
      dynamic d, DateTime baslangic, DateTime bitis) async {
    final startCtrl =
        TextEditingController(text: DateFormat("HH:mm").format(baslangic));
    final endCtrl =
        TextEditingController(text: DateFormat("HH:mm").format(bitis));

    DateTime selectedDate = baslangic;
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Dersi Ertele"),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                DateFormat("dd MMMM yyyy", "tr").format(selectedDate),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: startCtrl,
                inputFormatters: [TimeInputFormatter()],
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Başlangıç (HH:mm)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.length != 5 ? "Saat girin" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: endCtrl,
                inputFormatters: [TimeInputFormatter()],
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Bitiş (HH:mm)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.length != 5 ? "Saat girin" : null,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) selectedDate = picked;
                },
                child: const Text("Tarih Değiştir"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              final s = startCtrl.text.split(":");
              final e = endCtrl.text.split(":");

              final newStart = DateTime(
                selectedDate.year,
                selectedDate.month,
                selectedDate.day,
                int.parse(s[0]),
                int.parse(s[1]),
              );

              final newEnd = DateTime(
                selectedDate.year,
                selectedDate.month,
                selectedDate.day,
                int.parse(e[0]),
                int.parse(e[1]),
              );

              if (!newEnd.isAfter(newStart)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Bitiş başlangıçtan sonra olmalı"),
                  ),
                );
                return;
              }

              Navigator.pop(context);

              await ApiService.postponeLesson(
                teacherEmail: widget.email,
                dersId: d["id"],
                baslangic: newStart,
                bitis: newEnd,
              );

              loadAll();
            },
            child: const Text("Kaydet"),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(String text, IconData icon, VoidCallback onTap,
      {bool danger = false}) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shape: const StadiumBorder(),
        backgroundColor: danger ? Colors.red : Colors.grey.shade200,
        foregroundColor: danger ? Colors.white : Colors.black87,
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
    );
  }

  Future<void> addLesson() async {
    final dersCtrl = TextEditingController();
    final startCtrl = TextEditingController();
    final endCtrl = TextEditingController();
    final derslikCtrl = TextEditingController();
    String? selectedStudent;
    DateTime? selectedDate;
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Yeni Ders Ekle"),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              hint: const Text("Öğrenci Seç"),
              items: students.map<DropdownMenuItem<String>>((s) {
                return DropdownMenuItem(
                  value: s["email"],
                  child: Text("${s["isim"]} (${s["sinif"]})"),
                );
              }).toList(),
              onChanged: (v) => selectedStudent = v,
              validator: (v) => v == null ? "Öğrenci seçin" : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: dersCtrl,
              decoration: const InputDecoration(
                labelText: "Ders Adı",
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? "Zorunlu" : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: derslikCtrl,
              decoration: const InputDecoration(
              labelText: "Derslik",
              border: OutlineInputBorder(),
               ),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: startCtrl,
              inputFormatters: [TimeInputFormatter()],
              decoration: const InputDecoration(
                labelText: "Başlangıç (HH:mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: endCtrl,
              inputFormatters: [TimeInputFormatter()],
              decoration: const InputDecoration(
                labelText: "Bitiş (HH:mm)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                selectedDate = await showDatePicker(
                  context: context,
                  initialDate: selectedDay,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2035),
                );
              },
              child: const Text("Tarih Seç"),
            ),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate() ||
                  selectedDate == null) return;

              final s = startCtrl.text.split(":");
              final e = endCtrl.text.split(":");

              final baslangic = DateTime(
                selectedDate!.year,
                selectedDate!.month,
                selectedDate!.day,
                int.parse(s[0]),
                int.parse(s[1]),
              );

              final bitis = DateTime(
                selectedDate!.year,
                selectedDate!.month,
                selectedDate!.day,
                int.parse(e[0]),
                int.parse(e[1]),
              );

              Navigator.pop(context);

              await ApiService.teacherCreateLesson(
                teacherEmail: widget.email,
                studentEmail: selectedStudent!,
                dersAdi: dersCtrl.text.trim(),
                baslangic: baslangic,
                bitis: bitis,
                derslik: derslikCtrl.text.trim(),

              );

              loadAll();
            },
            child: const Text("Kaydet"),
          ),
        ],
      ),
    );
  }
}



class TimeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 4) return oldValue;

    String text = digits;
    if (digits.length >= 3) {
      text = '${digits.substring(0, 2)}:${digits.substring(2)}';
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
