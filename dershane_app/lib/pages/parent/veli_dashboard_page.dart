import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import 'veli_students_page.dart';
import 'veli_profile_page.dart';

class VeliDashboardPage extends StatefulWidget {
  final String veliEmail;
  final String veliIsim;

  const VeliDashboardPage({
    super.key,
    required this.veliEmail,
    required this.veliIsim,
  });

  @override
  State<VeliDashboardPage> createState() => _VeliDashboardPageState();
}

class _VeliDashboardPageState extends State<VeliDashboardPage> {
  int unreadCount = 0;

  @override
  void initState() {
    super.initState();
    fetchUnreadCount();
  }

  Future<void> fetchUnreadCount() async {
    try {
      final count = await ApiService.getUnreadNotificationCount(
        email: widget.veliEmail,
        role: "parent",
      );

      if (!mounted) return;
      setState(() => unreadCount = count);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002781),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===================== ÜST BAR =====================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Merhaba, ${widget.veliIsim}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Row(
                    children: [
                      // 🔔 BİLDİRİM
                      Stack(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.notifications,
                              color: Colors.white,
                            ),
                            onPressed: () async {
                              await Navigator.pushNamed(
                                context,
                                "/parent-notifications",
                                arguments: {
                                  "email": widget.veliEmail,
                                  "role": "parent",
                                },
                              );
                              fetchUnreadCount();
                            },
                          ),
                          if (unreadCount > 0)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  unreadCount > 9
                                      ? "9+"
                                      : unreadCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),

                      // 👤 PROFİL
                      IconButton(
                        icon: const Icon(Icons.person, color: Colors.white),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  VeliProfilePage(veliEmail: widget.veliEmail),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // ===================== ÇOCUĞUM =====================
              buildLargeMenuSquare(
                icon: Icons.family_restroom,
                title: "Çocuğum",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VeliStudentsPage(
                        veliEmail: widget.veliEmail,
                        veliIsim: widget.veliIsim,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),

              // ===================== ÖDEME =====================
              buildLargeMenuSquare(
                icon: Icons.payments_outlined,
                title: "Ödeme",
                onTap: () {
                  // 🔜 Birazdan yazacağımız ödeme sayfası
                  Navigator.pushNamed(
                    context,
                    "/parent-payment",
                    arguments: {
                      "email": widget.veliEmail,
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔵 Büyük kare kart
  Widget buildLargeMenuSquare({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.20),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 45, color: const Color(0xFF002781)),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF002781),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
