import 'package:flutter/material.dart';
import '../../api/api_service.dart';

class ParentNotificationsPage extends StatefulWidget {
  final String email;
  final String role; // "parent"

  const ParentNotificationsPage({
    super.key,
    required this.email,
    this.role = "parent",
  });

  @override
  State<ParentNotificationsPage> createState() =>
      _ParentNotificationsPageState();
}

class _ParentNotificationsPageState extends State<ParentNotificationsPage> {
  final Color themeColor = const Color(0xFF002781);

  bool loading = true;
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  // -------------------------------------------------
  // BİLDİRİMLERİ GETİR
  // -------------------------------------------------
  Future<void> loadNotifications() async {
    setState(() => loading = true);

    try {
      final List<dynamic> data = await ApiService.getNotifications(
        email: widget.email,
        role: widget.role,
      );

      if (!mounted) return;

      setState(() {
        items = data.cast<Map<String, dynamic>>();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Bildirimler alınamadı: $e")),
      );
    }
  }

  // -------------------------------------------------
  // BİLDİRİM AÇ
  // -------------------------------------------------
Future<void> openNotification(Map<String, dynamic> n) async {
  try {
    if (n["is_read"] == false) {
      final markedRead = await ApiService.markNotificationRead(
        id: n["id"],
        email: widget.email,
        role: "parent",
      );

      if (!mounted || !markedRead) return;
      setState(() {
        final idx = items.indexWhere((x) => x["id"] == n["id"]);
        if (idx != -1) {
          items[idx]["is_read"] = true;
        }
      });
    }
  } catch (_) {}

  if (mounted && n["redirect_page"] == "/parent-payment") {
    Navigator.pushNamed(
      context,
      "/parent-payment",
      arguments: {"email": widget.email},
    );
  }
}


  // -------------------------------------------------
  // UI
  // -------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF27293D),
        elevation: 0,
        title: const Text(
          "Bildirimler",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF4F6FB),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
        ),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: loadNotifications,
                child: items.isEmpty
                    ? _emptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final n = items[i];
                          final bool isRead = n["is_read"] == true;

                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => openNotification(n),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isRead
                                    ? Colors.white
                                    : const Color(0xFFEFF3FF),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withOpacity(0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 92,
                                    decoration: BoxDecoration(
                                      color: isRead
                                          ? Colors.grey.shade300
                                          : themeColor,
                                      borderRadius:
                                          const BorderRadius.only(
                                        topLeft:
                                            Radius.circular(18),
                                        bottomLeft:
                                            Radius.circular(18),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              _typeChip(
                                                  n["type"] ?? ""),
                                              const Spacer(),
                                              Text(
                                                _prettyDate(
                                                    n["created_at"]),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors
                                                      .grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            (n["title"] ?? "")
                                                .toString(),
                                            maxLines: 1,
                                            overflow:
                                                TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: isRead
                                                  ? FontWeight.w600
                                                  : FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            (n["message"] ?? "")
                                                .toString(),
                                            maxLines: 2,
                                            overflow:
                                                TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors
                                                  .grey.shade800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
      ),
    );
  }

  // -------------------------------------------------
  // BOŞ STATE
  // -------------------------------------------------
  Widget _emptyState() {
    return ListView(
      children: [
        const SizedBox(height: 140),
        Icon(
          Icons.notifications_none,
          size: 70,
          color: themeColor.withOpacity(0.6),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            "Şu an bildirim yok 🙂",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF002781),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            "Çocuğunuzla ilgili bildirimler burada görünecek",
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------
  // CHIP
  // -------------------------------------------------
  Widget _typeChip(String type) {
    String label = type;
    switch (type) {
      case "lesson_program":
        label = "Ders";
        break;
      case "study_program":
        label = "Çalışma";
        break;
      case "homework":
        label = "Ödev";
        break;
      case "payment":
        label = "Ödeme";
        break;
      case "attendance":
        label = "Devamsızlık";
        break;
      case "homework_done":
        label = "Ödev Tamamlandı";
        break;
      case "study_done":
        label = "Çalışma Tamamlandı";
        break;
    }

    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: themeColor.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF002781),
        ),
      ),
    );
  }

  // -------------------------------------------------
  // TARİH FORMAT
  // -------------------------------------------------
  String _prettyDate(dynamic createdAt) {
    try {
      final dt = DateTime.parse(createdAt.toString()).toLocal();
      String two(int v) => v.toString().padLeft(2, "0");
      return "${two(dt.day)}.${two(dt.month)}.${dt.year} "
          "${two(dt.hour)}:${two(dt.minute)}";
    } catch (_) {
      return "";
    }
  }
}
