import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class StudentChangePasswordPage extends StatefulWidget {
  final String email;

  const StudentChangePasswordPage({super.key, required this.email});

  @override
  State<StudentChangePasswordPage> createState() =>
      _StudentChangePasswordPageState();
}

class _StudentChangePasswordPageState
    extends State<StudentChangePasswordPage> {
  final oldCtrl = TextEditingController();
  final newCtrl = TextEditingController();
  final newAgainCtrl = TextEditingController();

  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),

      appBar: AppBar(
        backgroundColor: const Color(0xFF27293D),
        elevation: 0,
        centerTitle: true,
        title: const Text("Şifre Değiştir",
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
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
                  buildInput("Eski Şifre", oldCtrl),
                  const SizedBox(height: 16),
                  buildInput("Yeni Şifre", newCtrl),
                  const SizedBox(height: 16),
                  buildInput("Yeni Şifre (Tekrar)", newAgainCtrl),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ===================== ONAYLA BUTONU =====================
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: loading ? null : changePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Onayla",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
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

  // ===================== GİRİŞ ALANI TASARIMI =====================
  Widget buildInput(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          obscureText: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1E1E2C),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white38),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.blueAccent, width: 1.4),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  // ===================== ŞİFRE DEĞİŞTİRME =====================
  Future<void> changePassword() async {
    final oldP = oldCtrl.text.trim();
    final newP = newCtrl.text.trim();
    final againP = newAgainCtrl.text.trim();

    if (oldP.isEmpty || newP.isEmpty || againP.isEmpty) {
      showMsg("Lütfen tüm alanları doldurun.");
      return;
    }

    if (newP != againP) {
      showMsg("Yeni şifreler eşleşmiyor.");
      return;
    }

    setState(() => loading = true);

    final ok = await ApiService.changeStudentPassword(
      email: widget.email,
      oldPass: oldP,
      newPass: newP,
    );

    setState(() => loading = false);

    if (ok) {
      showMsg("Şifre değiştirildi.", success: true);
      Navigator.pop(context);
    } else {
      showMsg("Eski şifre yanlış.");
    }
  }

  void showMsg(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }
}
