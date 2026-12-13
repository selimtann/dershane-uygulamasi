import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../../api/demo_api_client.dart';

import '../student/student_home.dart';
import '../parent/veli_dashboard_page.dart';
import '../teacher/teacher_dashboard_page.dart';   // <-- EKLENDİ

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool loading = false;
  String errorMessage = "";

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      loading = true;
      errorMessage = "";
    });

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    final result = await ApiService.loginOgrenci(email, password);

    if (!mounted) return;
    setState(() => loading = false);

    if (result == null) {
      setState(() {
        errorMessage = "Sunucuya bağlanılamadı. Django'nun çalıştığını kontrol edin.";
      });
      return;
    }
    if (result["status"] != "ok") {
      setState(() => errorMessage = "Geçersiz e-posta veya şifre.");
      return;
    }

    final role   = result["role"];
    final isim   = result["isim"];
    final emailVal = result["email"];

    // ------------------------------------------
    // ÖĞRENCİ
    // ------------------------------------------
    if (role == "ogrenci") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => StudentHomePage(
            studentEmail: emailVal,
            studentName: isim,
          ),
        ),
      );
      return;
    }

    // ------------------------------------------
    // VELİ
    // ------------------------------------------
    if (role == "veli") {
      Navigator.pushReplacementNamed(
        context,
        "/veli-dashboard",
        arguments: {
          "isim": isim,
          "email": emailVal,
        },
      );
      return;
    }

    // ------------------------------------------
    // ÖĞRETMEN  <-- ARTIK HAZIR
    // ------------------------------------------
    if (role == "ogretmen") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TeacherDashboardPage(
            teacherEmail: emailVal,
            teacherName: isim,
          ),
        ),
      );
      return;
    }

    setState(() => errorMessage = "Bilinmeyen kullanıcı tipi.");
  }

  void _loginAsDemo(String role) {
    emailController.text = DemoConfig.email(role);
    passwordController.text = DemoConfig.password;
    _login();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002781),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              Image.asset(
                "assets/images/logo.png",
                width: 220,   // LOGO BÜYÜTÜLDÜ
              ),

              const SizedBox(height: 15),

              const Text(
                "Özel Ders Ofisi",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 45),

              if (DemoConfig.enabled) ...[
                const Text('Demo hesabı seç', style: TextStyle(color: Colors.white)),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (name, role) in const [
                      ('Öğrenci', 'ogrenci'),
                      ('Veli', 'veli'),
                      ('Öğretmen', 'ogretmen'),
                    ])
                      FilledButton.tonal(
                        onPressed: loading ? null : () => _loginAsDemo(role),
                        child: Text(name),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
              ],

              // E-posta
              TextField(
                controller: emailController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "E-posta",
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Şifre
              TextField(
                controller: passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Şifre",
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              if (errorMessage.isNotEmpty)
                Text(
                  errorMessage,
                  style: const TextStyle(color: Colors.redAccent),
                ),

              const SizedBox(height: 25),

              GestureDetector(
                onTap: loading ? null : _login,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: loading
                        ? const CircularProgressIndicator(color: Color(0xFF002781))
                        : const Text(
                            "Giriş Yap",
                            style: TextStyle(
                              color: Color(0xFF002781),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, '/general-announcements'),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Genel Duyurular'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
