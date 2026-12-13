import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import 'student_change_password.dart'; // Şifre değiştirme sayfasına gitmek için gerekli

class StudentProfilePage extends StatefulWidget {
  final String email;

  const StudentProfilePage({super.key, required this.email});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  Map<String, dynamic>? user;
  bool loading = true;
  bool editingPhone = false;

  final TextEditingController phoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final data = await ApiService.getStudentProfile(widget.email);
    setState(() {
      user = data;
      loading = false;
      if (user != null) {
        phoneCtrl.text = user!["ogrenci"]["telefon"] ?? "";
      }
    });
  }

  Future<void> updatePhone() async {
    final ok = await ApiService.updatePhone(
      email: widget.email,
      telefon: phoneCtrl.text.trim(),
    );

    if (ok) {
      setState(() => editingPhone = false);
      loadProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Telefon numarası güncellendi")),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Güncellenemedi")),
        );
      }
    }
  }

  Widget infoCard({
    required IconData icon,
    required String title,
    required String value,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2F3147),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.lightBlueAccent, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget statCard(String title, int value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2F3147),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style:
                      const TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 4),
              Text(
                value.toString(),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF27293D),
        title: const Text("Profilim", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : user == null
              ? const Center(
                  child: Text("Profil bulunamadı",
                      style: TextStyle(color: Colors.white70, fontSize: 18)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      infoCard(
                        icon: Icons.person,
                        title: "Ad Soyad",
                        value:
                            "${user!["ogrenci"]["isim"]} ${user!["ogrenci"]["soyisim"]}",
                      ),
                      infoCard(
                        icon: Icons.email,
                        title: "E-posta",
                        value: user!["ogrenci"]["email"],
                      ),
                      editingPhone
                          ? Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2F3147),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Telefon",
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 14)),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: phoneCtrl,
                                    keyboardType: TextInputType.phone,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      filled: true,
                                      fillColor: Color(0xFF1E1E2C),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide:
                                            BorderSide(color: Colors.white38),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide:
                                            BorderSide(color: Colors.blue),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      ElevatedButton(
                                        onPressed: updatePhone,
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blue),
                                        child: const Text("Kaydet", style: TextStyle(color: Colors.white)),
                                      ),
                                      const SizedBox(width: 10),
                                      TextButton(
                                        onPressed: () =>
                                            setState(() => editingPhone = false),
                                        child: const Text("İptal",
                                            style: TextStyle(color: Colors.white)),
                                      )
                                    ],
                                  )
                                ],
                              ),
                            )
                          : infoCard(
                              icon: Icons.phone,
                              title: "Telefon",
                              value: (user!["ogrenci"]["telefon"] ?? "").isEmpty
                                  ? "Belirtilmemiş"
                                  : user!["ogrenci"]["telefon"],
                              trailing: TextButton(
                                onPressed: () =>
                                    setState(() => editingPhone = true),
                                child: const Text("Düzenle",
                                    style: TextStyle(
                                        color: Colors.lightBlueAccent)),
                              ),
                            ),
                      infoCard(
                        icon: Icons.school,
                        title: "Sınıf",
                        value: user!["ogrenci"]["sinif"].toString(),
                      ),
                      const SizedBox(height: 20),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text("İstatistikler",
                            style:
                                TextStyle(color: Colors.white, fontSize: 20)),
                      ),
                      const SizedBox(height: 12),
                      statCard("Toplam Test", user!["istatistik"]["toplam_test"],
                          Icons.leaderboard, Colors.blueAccent),
                      const SizedBox(height: 12),
                      statCard("Toplam Soru", user!["istatistik"]["toplam_soru"],
                          Icons.help, Colors.cyanAccent),
                      const SizedBox(height: 12),
                      statCard("Doğru", user!["istatistik"]["toplam_dogru"],
                          Icons.check_circle, Colors.greenAccent),
                      const SizedBox(height: 12),
                      statCard("Yanlış", user!["istatistik"]["toplam_yanlis"],
                          Icons.close, Colors.redAccent),
                      const SizedBox(height: 12),
                      statCard("Boş", user!["istatistik"]["toplam_bos"],
                          Icons.circle_outlined, Colors.orangeAccent),
                      const SizedBox(height: 12),
                      statCard(
                          "Tamamlanan Çalışma",
                          user!["istatistik"]["tamamlanan_plan"],
                          Icons.task_alt,
                          Colors.lightGreenAccent),
                      const SizedBox(height: 30),

                      // ŞİFRE DEĞİŞTİR BUTONU
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 20),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.lock, color: Colors.white),
                        label: const Text("Şifre Değiştir",
                            style: TextStyle(color: Colors.white, fontSize: 18)),
                        onPressed: () {
                          // Eğer StudentChangePasswordPage sınıfın varsa burası çalışır:
                           Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StudentChangePasswordPage(email: widget.email),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // ÇIKIŞ BUTONU
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 20),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.logout, color: Colors.white),
                        label: const Text("Çıkış Yap",
                            style: TextStyle(color: Colors.white, fontSize: 18)),
                        onPressed: () {
                          // Çıkış yapınca login sayfasına atar
                          Navigator.pushNamedAndRemoveUntil(
                              context, '/', (route) => false);
                        },
                      ),
                    ],
                  ),
                ),
    );
  }
}
