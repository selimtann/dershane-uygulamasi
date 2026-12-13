import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../api/api_service.dart';

const Color primaryBlue = Color(0xFF002781);
const Color lightBlue = Color(0xFFE8ECF8);
const Color softGray = Color(0xFFF4F6FA);

class HomeworkCreatePage extends StatefulWidget {
  final dynamic lesson;
  final String teacherEmail;

  const HomeworkCreatePage({
    super.key,
    required this.lesson,
    required this.teacherEmail,
  });

  @override
  State<HomeworkCreatePage> createState() => _HomeworkCreatePageState();
}

class _HomeworkCreatePageState extends State<HomeworkCreatePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();

  DateTime assignedDate = DateTime.now();
  DateTime? dueDate;

  bool saving = false;

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;

    final baslangicStr =
        lesson["ertelendi_mi"] == true && lesson["ertelenen_baslangic"] != null
            ? lesson["ertelenen_baslangic"]
            : lesson["baslangic"];

    final bitisStr =
        lesson["ertelendi_mi"] == true && lesson["ertelenen_bitis"] != null
            ? lesson["ertelenen_bitis"]
            : lesson["bitis"];

    final baslangic = DateTime.parse(baslangicStr);
    final bitis = DateTime.parse(bitisStr);

    return Scaffold(
      backgroundColor: softGray,
      appBar: AppBar(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Ödev Oluştur"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= DERS BİLGİLERİ =================
            _sectionTitle("Ders Bilgileri"),
            _infoCard(
              children: [
                _infoRow("Ders", lesson["ders_adi"]),
                _infoRow(
                  "Öğrenci",
                  lesson["ogrenci_adi"] ?? "Öğrenci",
                ),

                // 🔥 DERSLİK EKLENDİ
                _infoRow(
                  "Derslik",
                  lesson["derslik"] ?? "-",
                ),

                _infoRow(
                  "Tarih",
                  DateFormat("dd MMMM yyyy", "tr").format(baslangic),
                ),
                _infoRow(
                  "Saat",
                  "${DateFormat("HH:mm").format(baslangic)} - ${DateFormat("HH:mm").format(bitis)}",
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ================= ÖDEV BİLGİLERİ =================
            _sectionTitle("Ödev Bilgileri"),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _input(
                      controller: titleCtrl,
                      label: "Ödev Başlığı",
                    ),
                    const SizedBox(height: 12),
                    _input(
                      controller: descCtrl,
                      label: "Açıklama",
                      maxLines: 4,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _dateBox(
                            label: "Verildiği Tarih",
                            date: assignedDate,
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: assignedDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2035),
                              );
                              if (picked != null) {
                                setState(() => assignedDate = picked);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _dateBox(
                            label: "Son Teslim",
                            date: dueDate,
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: dueDate ?? assignedDate,
                                firstDate: assignedDate,
                                lastDate: DateTime(2035),
                              );
                              if (picked != null) {
                                setState(() => dueDate = picked);
                              }
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: saving ? null : _saveHomework,
                        child: saving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Ödevi Kaydet",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= KAYDET =================
  Future<void> _saveHomework() async {
    if (!_formKey.currentState!.validate() || dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tüm alanları doldurun")),
      );
      return;
    }

    setState(() => saving = true);

    try {
      await ApiService.createHomework(
        teacherEmail: widget.teacherEmail,
        lessonId: widget.lesson["id"],
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        assignedDate: assignedDate,
        dueDate: dueDate!,
      );

      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  // ================= UI HELPERS =================
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: primaryBlue,
        ),
      ),
    );
  }

  Widget _infoCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: primaryBlue,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: (v) => v == null || v.isEmpty ? "Zorunlu" : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: softGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _dateBox({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: softGray,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        child: Text(
          date == null
              ? "Seçiniz"
              : DateFormat("dd.MM.yyyy").format(date),
        ),
      ),
    );
  }
}
