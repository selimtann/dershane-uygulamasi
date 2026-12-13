import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class TeacherProfilePage extends StatefulWidget {
  final String email;

  const TeacherProfilePage({super.key, required this.email});

  @override
  State<TeacherProfilePage> createState() => _TeacherProfilePageState();
}

class _TeacherProfilePageState extends State<TeacherProfilePage> {
  Map<String, dynamic>? teacher;
  List<dynamic> classes = [];

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final res = await ApiService.getTeacherProfile(widget.email);

    if (res != null && res["status"] == "ok") {
      setState(() {
        teacher = res["teacher"];
        classes = res["classes"] ?? [];
      });
    }
  }

  // ===================== TELEFON GÜNCELLE =====================
  void showPhoneEditDialog() {
    final controller = TextEditingController(text: teacher!["telefon"] ?? "");

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2F3147),
        title: const Text(
          "Telefon Güncelle",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1E1E2C),
            labelText: "Yeni Telefon",
            labelStyle: const TextStyle(color: Colors.white70),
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text("İptal", style: TextStyle(color: Colors.redAccent)),
          ),
          TextButton(
            onPressed: () async {
              final newPhone = controller.text.trim();
              Navigator.pop(context);

              final ok =
                  await ApiService.updateTeacherPhone(
		  email: widget.email,
		  phone: newPhone,
		);

              if (ok) {
                setState(() => teacher!["telefon"] = newPhone);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Telefon güncellendi"),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Güncelleme başarısız"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              "Kaydet",
              style: TextStyle(color: Colors.lightBlueAccent),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),

      appBar: AppBar(
        backgroundColor: const Color(0xFF27293D),
        elevation: 0,
        title: const Text("Profilim", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: teacher == null
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _profileCard(),
                  const SizedBox(height: 20),
                  _classesCard(),
                  const SizedBox(height: 30),

                  // ===================== ŞİFRE DEĞİŞTİR =====================
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.lock, color: Colors.white),
                    label: const Text(
                      "Şifre Değiştir",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        "/teacher-change-password",
                        arguments: {"email": teacher!["email"]},
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // ===================== ÇIKIŞ YAP =====================
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: const Text(
                      "Çıkış Yap",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/',
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  // ===================== PROFİL KARTI =====================
  Widget _profileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2F3147),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _infoTile("Ad Soyad",
              "${teacher!['isim']} ${teacher!['soyisim']}"),
          _infoTile("E-posta", teacher!["email"]),
          _infoTile(
            "Telefon",
            teacher!["telefon"] ?? "Belirtilmemiş",
            editable: true,
            onEdit: showPhoneEditDialog,
          ),
          _infoTile("Branş", teacher!["brans"] ?? "Belirtilmemiş"),
        ],
      ),
    );
  }

  // ===================== SINIFLAR =====================
  Widget _classesCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2F3147),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Sorumlu Olduğu Sınıflar",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...classes.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                "- $c",
                style:
                    const TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== BİLGİ SATIRI =====================
  Widget _infoTile(
    String label,
    String value, {
    bool editable = false,
    VoidCallback? onEdit,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          if (editable)
            GestureDetector(
              onTap: onEdit,
              child: const Text(
                "Düzenle",
                style: TextStyle(
                  color: Colors.lightBlueAccent,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
