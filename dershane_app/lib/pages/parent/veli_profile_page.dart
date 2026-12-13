import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class VeliProfilePage extends StatefulWidget {
  final String veliEmail;

  const VeliProfilePage({super.key, required this.veliEmail});

  @override
  State<VeliProfilePage> createState() => _VeliProfilePageState();
}

class _VeliProfilePageState extends State<VeliProfilePage> {
  Map<String, dynamic>? veliData;
  List<dynamic> children = [];

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    final data = await ApiService.getParentProfile(widget.veliEmail);
    if (data != null) {
      setState(() {
        veliData = data["veli"];
        children = data["ogrenciler"];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),

      appBar: AppBar(
        backgroundColor: const Color(0xFF27293D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Profilim",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),

      body: veliData == null
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _profileCard(),
                  const SizedBox(height: 20),
                  _childrenCard(),
                  const SizedBox(height: 30),

                  // ===================== ŞİFRE DEĞİŞTİR (ÖĞRENCİYLE AYNI) =====================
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
                        "/parent-change-password",
                        arguments: {"email": widget.veliEmail},
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // ===================== ÇIKIŞ YAP (ÖĞRENCİYLE AYNI) =====================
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

  // ========================= PROFİL KARTI =========================
  Widget _profileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2F3147),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _infoTile(
            "Ad Soyad",
            "${veliData!['isim']} ${veliData!['soyisim']}",
          ),
          _infoTile("E-posta", veliData!["email"]),
          _infoTile(
            "Telefon",
            veliData!["telefon"] ?? "Belirtilmemiş",
            isEditable: true,
          ),
        ],
      ),
    );
  }

  // ========================= ÇOCUKLAR KARTI =========================
  Widget _childrenCard() {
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
            "Çocuklarım",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ...children.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                "- ${c['isim']} ${c['soyisim']}  (${c['sinif']}. sınıf)",
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========================= BİLGİ SATIRI =========================
  Widget _infoTile(
    String label,
    String value, {
    bool isEditable = false,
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

          if (isEditable)
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  "/parent-update-phone",
                  arguments: {"email": veliData!["email"]},
                );
              },
              child: const Text(
                "Düzenle",
                style: TextStyle(
                  color: Colors.lightBlueAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
