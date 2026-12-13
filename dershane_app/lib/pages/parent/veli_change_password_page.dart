import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class ParentChangePasswordPage extends StatefulWidget {
  final String parentEmail;

  const ParentChangePasswordPage({super.key, required this.parentEmail});

  @override
  State<ParentChangePasswordPage> createState() =>
      _ParentChangePasswordPageState();
}

class _ParentChangePasswordPageState extends State<ParentChangePasswordPage> {
  final oldPassController = TextEditingController();
  final newPassController = TextEditingController();
  final newPassAgainController = TextEditingController();

  bool loading = false;

  Future<void> changePassword() async {
    final oldP = oldPassController.text.trim();
    final newP = newPassController.text.trim();
    final againP = newPassAgainController.text.trim();

    if (oldP.isEmpty || newP.isEmpty || againP.isEmpty) {
      showMessage("Lütfen tüm alanları doldurun.");
      return;
    }

    if (newP != againP) {
      showMessage("Yeni şifreler eşleşmiyor.");
      return;
    }

    setState(() => loading = true);

    bool ok = await ApiService.changeParentPassword(
      email: widget.parentEmail,
      oldPassword: oldP,
      newPassword: newP,
    );

    setState(() => loading = false);

    if (ok) {
      showMessage("Şifre başarıyla değiştirildi!", success: true);
      Navigator.pop(context);
    } else {
      showMessage("Eski şifre yanlış veya işlem başarısız.");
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
        title: const Text("Şifre Değiştir", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===================== KART =====================
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2F3147),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  buildInput("Eski Şifre", oldPassController),
                  const SizedBox(height: 16),
                  buildInput("Yeni Şifre", newPassController),
                  const SizedBox(height: 16),
                  buildInput("Yeni Şifre (Tekrar)", newPassAgainController),
                ],
              ),
            ),

            const SizedBox(height: 25),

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

  Widget buildInput(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1E1E2C),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
