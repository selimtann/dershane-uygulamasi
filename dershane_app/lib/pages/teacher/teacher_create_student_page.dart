import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class TeacherCreateStudentPage extends StatefulWidget {
  final String email; // öğretmen email (oluşturan)

  const TeacherCreateStudentPage({
    super.key,
    required this.email,
  });

  @override
  State<TeacherCreateStudentPage> createState() =>
      _TeacherCreateStudentPageState();
}

class _TeacherCreateStudentPageState
    extends State<TeacherCreateStudentPage> {
  final _formKey = GlobalKey<FormState>();

  // -----------------------------
  // Öğrenci
  // -----------------------------
  final ogrIsimCtrl = TextEditingController();
  final ogrSoyisimCtrl = TextEditingController();
  final ogrEmailCtrl = TextEditingController();
  final ogrSinifCtrl = TextEditingController();

  // -----------------------------
  // Veli
  // -----------------------------
  final veliIsimCtrl = TextEditingController();
  final veliSoyisimCtrl = TextEditingController();
  final veliEmailCtrl = TextEditingController();
  final veliTelefonCtrl = TextEditingController();

  // -----------------------------
  // Öğretmen seçimi
  // -----------------------------
  List<dynamic> teachers = [];
  String? selectedTeacherEmail;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadTeachers();
  }

  // -----------------------------
  // ÖĞRETMENLERİ GETİR
  // -----------------------------
  Future<void> loadTeachers() async {
    try {
      final data = await ApiService.getTeachers();
      if (!mounted) return;
      setState(() => teachers = data);
    } catch (_) {}
  }

  // -----------------------------
  // KAYDI OLUŞTUR
  // -----------------------------
  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedTeacherEmail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen atanacak öğretmeni seçin")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final res = await ApiService.teacherCreateStudent({
        "teacher_email": widget.email, // kaydı oluşturan
        "selected_teacher_email": selectedTeacherEmail, // atanacak

        "ogrenci_isim": ogrIsimCtrl.text.trim(),
        "ogrenci_soyisim": ogrSoyisimCtrl.text.trim(),
        "ogrenci_email": ogrEmailCtrl.text.trim(),
        "ogrenci_sinif": ogrSinifCtrl.text.trim(),

        "veli_isim": veliIsimCtrl.text.trim(),
        "veli_soyisim": veliSoyisimCtrl.text.trim(),
        "veli_email": veliEmailCtrl.text.trim(),
        "veli_telefon": veliTelefonCtrl.text.trim(),
      });

      if (!mounted) return;

      if (res != null && res["status"] == "ok") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Öğrenci ve veli başarıyla oluşturuldu"),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res?["message"] ?? "Hata oluştu"),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: $e")),
      );
    }

    if (mounted) setState(() => loading = false);
  }

  // -----------------------------
  // UI
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002781),
      appBar: AppBar(
        backgroundColor: const Color(0xFF002781),
        elevation: 0,
        title: const Text(
          "Yeni Öğrenci Kaydı",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFFF4F6FB),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _sectionTitle("Atanacak Öğretmen"),

              DropdownButtonFormField<String>(
                value: selectedTeacherEmail,
                items: teachers.map<DropdownMenuItem<String>>((t) {
                  return DropdownMenuItem(
                    value: t["email"],
                    child: Text("${t["isim"]} (${t["brans"]})"),
                  );
                }).toList(),
                onChanged: (v) =>
                    setState(() => selectedTeacherEmail = v),
                validator: (v) =>
                    v == null ? "Öğretmen seçiniz" : null,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _sectionTitle("Öğrenci Bilgileri"),
              _field(ogrIsimCtrl, "Öğrenci Adı"),
              _field(ogrSoyisimCtrl, "Öğrenci Soyadı"),
              _field(ogrEmailCtrl, "Öğrenci Email"),
              _field(ogrSinifCtrl, "Sınıf"),

              const SizedBox(height: 24),

              _sectionTitle("Veli Bilgileri"),
              _field(veliIsimCtrl, "Veli Adı"),
              _field(veliSoyisimCtrl, "Veli Soyadı"),
              _field(veliEmailCtrl, "Veli Email"),
              _field(
                veliTelefonCtrl,
                "Veli Telefon (opsiyonel)",
                required: false,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF002781),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: loading ? null : submit,
                  child: loading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          "Kaydı Oluştur",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -----------------------------
  // BİLEŞENLER
  // -----------------------------
  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        t,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF002781),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        validator: required
            ? (v) =>
                (v == null || v.trim().isEmpty) ? "Zorunlu alan" : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
