import 'package:flutter/material.dart';
import '../../api/api_service.dart'; // 🔥 EKLENDİ

class VeliPaymentPage extends StatefulWidget {
  final String veliEmail;

  const VeliPaymentPage({
    super.key,
    required this.veliEmail,
  });

  @override
  State<VeliPaymentPage> createState() => _VeliPaymentPageState();
}

class _VeliPaymentPageState extends State<VeliPaymentPage> {
  bool paid = false;
  final TextEditingController noteCtrl = TextEditingController();


  String? studentName;
  bool loading = true;


  @override
  void initState() {
    super.initState();
    fetchStudent();
  }


Future<void> fetchStudent() async {
  try {
    final res = await ApiService.getParentProfile(widget.veliEmail);

    if (res == null || res["ogrenciler"] == null) {
      setState(() {
        studentName = "Öğrenci bulunamadı";
        loading = false;
      });
      return;
    }

    final List students = res["ogrenciler"] as List;

    if (students.isNotEmpty) {
      final s = students.first;
      setState(() {
        studentName = "${s["isim"]} ${s["soyisim"]}";
        loading = false;
      });
    } else {
      setState(() {
        studentName = "Öğrenci bulunamadı";
        loading = false;
      });
    }
  } catch (e) {
    setState(() {
      studentName = "Hata oluştu";
      loading = false;
    });
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002781),
      appBar: AppBar(
        backgroundColor: const Color(0xFF002781),
        elevation: 0,
        title: const Text(
          "Ödeme Bildirimi",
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔥 SADECE BURASI DEĞİŞTİ
            _infoTile(
              "Öğrenci",
              loading ? "Yükleniyor..." : (studentName ?? "-"),
            ),

            // ⛔ DOKUNULMADI
            _infoTile("Ödeme Tarihi", "01.01.2026"),
            _infoTile("Tutar", "5.000 ₺"),

            const SizedBox(height: 20),

            CheckboxListTile(
              value: paid,
              onChanged: (v) => setState(() => paid = v ?? false),
              title: const Text("Ödemeyi yaptım"),
              activeColor: const Color(0xFF002781),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: noteCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Not eklemek ister misiniz? (opsiyonel)",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      paid ? const Color(0xFF002781) : Colors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.send, color: Colors.white),
                label: const Text(
                  "Öğretmene Bildir",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                onPressed: paid
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Ödeme bildirimi gönderildi"),
                          ),
                        );
                        Navigator.pop(context);
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 14, color: Colors.black54)),
          Text(value,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
