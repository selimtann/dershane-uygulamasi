import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class TeacherChangePasswordPage extends StatefulWidget {
  final String email;

  const TeacherChangePasswordPage({super.key, required this.email});

  @override
  State<TeacherChangePasswordPage> createState() =>
      _TeacherChangePasswordPageState();
}

class _TeacherChangePasswordPageState extends State<TeacherChangePasswordPage> {
  final oldPass = TextEditingController();
  final newPass = TextEditingController();
  final newPassAgain = TextEditingController();

  bool loading = false;

  Future<void> changePassword() async {
    final oldP = oldPass.text.trim();
    final newP = newPass.text.trim();
    final againP = newPassAgain.text.trim();

    if (oldP.isEmpty || newP.isEmpty || againP.isEmpty) {
      showMessage("Lütfen tüm alanları doldurun.");
      return;
    }

    if (newP != againP) {
      showMessage("Yeni şifreler eşleşmiyor.");
      return;
    }

    setState(() => loading = true);

    bool ok = await ApiService.changeTeacherPassword(
      email: widget.email,
      oldPassword: oldP,
      newPassword: newP,
    );

    setState(() => loading = false);

    if (ok) {
      showMessage("Şifre başarıyla değiştirildi!", success: true);
      Navigator.pop(context);
    } else {
      showMessage("Eski şifre hatalı veya işlem başarısız.");
    }
  }

  void showMessage(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: success ? Colors.green : Colors.red,
        content: Text(msg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),

      appBar: AppBar(
        backgroundColor: const Color(0xFF27293D),
        elevation: 0,
        title: const Text("Şifre Değiştir",
            style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===================== KUTU =====================
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2F3147),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _input("Eski Şifre", oldPass),
                  const SizedBox(height: 16),
                  _input("Yeni Şifre", newPass),
                  const SizedBox(height: 16),
                  _input("Yeni Şifre (Tekrar)", newPassAgain),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ===================== ONAYLA BUTONU =====================
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B7BEC),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: loading ? null : changePassword,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Onayla",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1E1E2C),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white24),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white24),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.blueAccent),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
