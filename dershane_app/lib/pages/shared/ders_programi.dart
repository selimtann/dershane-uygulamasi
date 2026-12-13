import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class DersProgramiPage extends StatefulWidget {
  final String studentEmail;
  final bool readOnly;

  const DersProgramiPage({
    Key? key,
    required this.studentEmail,
    this.readOnly = true,
  }) : super(key: key);

  @override
  State<DersProgramiPage> createState() => _DersProgramiPageState();
}

class _DersProgramiPageState extends State<DersProgramiPage> {
  List<dynamic> programList = [];
  bool loading = true;

  static const Color mainBlue = Color(0xFF002366);

  @override
  void initState() {
    super.initState();
    fetchProgram();
  }

  Future<void> fetchProgram() async {
    final result = await ApiService.getDersProgrami(widget.studentEmail);

    setState(() {
      programList = result ?? [];
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainBlue,
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        title: const Text(
          "Ders Programı",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : programList.isEmpty
              ? const Center(
                  child: Text(
                    "Ders programı bulunamadı.",
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: programList.length,
                  itemBuilder: (context, index) {
                    final ders = programList[index];
                    return _lessonCard(ders);
                  },
                ),
    );
  }

  // ================== DERS KARTI ==================
  Widget _lessonCard(dynamic ders) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ders adı
          Text(
            ders["ders_adi"] ?? "Ders",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 8),

          // Gün + Saat (backend'den geliyor)
          Row(
            children: [
              _infoChip(ders["gun"] ?? "-"),
              const SizedBox(width: 8),
              _infoChip(ders["saat"] ?? "Saat yok"),
            ],
          ),

          const SizedBox(height: 12),

          // Derslik
          Text(
            "Derslik: ${ders["derslik"] ?? "-"}",
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),

          const SizedBox(height: 4),

          // Öğretmen
          Text(
            "Öğretmen: ${ders["ogretmen"] ?? "-"}",
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),

          // 🔥 SADECE ÖĞRETMEN İÇİN
          if (!widget.readOnly) ...[
            const SizedBox(height: 16),
            Divider(color: Colors.white.withOpacity(0.2)),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _actionButton(
                  text: "Ödev Ver",
                  icon: Icons.edit_note,
                  onTap: () {},
                ),
                _actionButton(
                  text: "Yoklama Al",
                  icon: Icons.check_circle_outline,
                  onTap: () {},
                ),
                _actionButton(
                  text: "Dersi Ertele",
                  icon: Icons.schedule,
                  onTap: () {},
                ),
                _actionButton(
                  text: "Dersi İptal Et",
                  icon: Icons.cancel,
                  danger: true,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ================== CHIP ==================
  Widget _infoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ================== BUTON ==================
  Widget _actionButton({
    required String text,
    required IconData icon,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: danger
              ? Colors.red.withOpacity(0.15)
              : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: danger ? Colors.red : Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                color: danger ? Colors.red : Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
