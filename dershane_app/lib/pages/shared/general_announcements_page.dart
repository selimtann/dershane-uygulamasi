import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class GeneralAnnouncementsPage extends StatefulWidget {
  const GeneralAnnouncementsPage({super.key});

  @override
  State<GeneralAnnouncementsPage> createState() =>
      _GeneralAnnouncementsPageState();
}

class _GeneralAnnouncementsPageState extends State<GeneralAnnouncementsPage> {
  List announcements = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchAnnouncements();
  }

  Future<void> fetchAnnouncements() async {
    final res = await ApiService.getGeneralAnnouncements();
    if (!mounted) return;
    if (res != null && res["status"] == "ok") {
      setState(() {
        announcements = res["data"];
        loading = false;
      });
    } else {
      setState(() => loading = false);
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
          "Genel Duyurular",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : announcements.isEmpty
              ? const Center(
                  child: Text(
                    "Henüz duyuru yok.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: announcements.length,
                  itemBuilder: (context, index) {
                    final a = announcements[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a["baslik"] ?? "",
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF002781),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            a["icerik"] ?? "",
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
