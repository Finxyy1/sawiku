import 'package:flutter/material.dart';
import 'search_pages.dart';
import 'detection_pages.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _menuCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradient,
    required Color shadowColor,
    required Widget page,
    required int index,
  }) {
    final delayedAnim = CurvedAnimation(
      parent: _controller,
      curve: Interval(index * 0.15, 1.0, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: delayedAnim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(delayedAnim),
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, anim, __) => page,
              transitionsBuilder: (_, anim, __, child) =>
                  FadeTransition(opacity: anim, child: child),
              transitionDuration: const Duration(milliseconds: 350),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: shadowColor.withOpacity(0.30),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 26, color: Colors.white),
                  ),
                  const Spacer(),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.72),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.height < 680;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D1B2A), Color(0xFF1B2D3E), Color(0xFF243B4A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.055,
                vertical: 8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: isSmall ? 16 : 28),

                  // Top bar
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "LeafScan",
                                style: TextStyle(
                                  fontSize: isSmall ? 28 : 32,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Sistem Deteksi Daun Sawi",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.45),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.12),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.eco_outlined,
                              color: const Color(0xFF56CFB2),
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: isSmall ? 24 : 36),

                  // Banner
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: isSmall ? 18 : 22,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1D4E5F), Color(0xFF163040)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.08),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Deteksi Lebih Cepat",
                                    style: TextStyle(
                                      fontSize: isSmall ? 15 : 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Gunakan kamera untuk mengidentifikasi\npenyakit pada daun sawi secara akurat.",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withOpacity(0.55),
                                      height: 1.6,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF56CFB2).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFF56CFB2).withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: const Text(
                                      "Berbasis AI",
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF56CFB2),
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Icon(
                              Icons.biotech_rounded,
                              size: isSmall ? 52 : 62,
                              color: const Color(0xFF56CFB2).withOpacity(0.25),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: isSmall ? 28 : 36),

                  // Section label
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Text(
                      "MENU",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(0.35),
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),

                  SizedBox(height: isSmall ? 12 : 16),

                  // Grid
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: size.width < 360 ? 0.88 : 0.95,
                    children: [
                      _menuCard(
                        context: context,
                        title: "Informasi Penyakit",
                        subtitle: "Cari & pelajari jenis penyakit",
                        icon: Icons.article_outlined,
                        gradient: const [Color(0xFF4776E6), Color(0xFF3AB0FF)],
                        shadowColor: const Color(0xFF4776E6),
                        page: const SearchPage(),
                        index: 0,
                      ),
                      _menuCard(
                        context: context,
                        title: "Deteksi Daun",
                        subtitle: "Scan foto daun sawi",
                        icon: Icons.document_scanner_outlined,
                        gradient: const [Color(0xFF11998E), Color(0xFF38EF7D)],
                        shadowColor: const Color(0xFF11998E),
                        page: const DetectionPage(),
                        index: 1,
                      ),
                    ],
                  ),

                  SizedBox(height: isSmall ? 28 : 40),

                  // Divider + footer
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      children: [
                        Divider(
                          color: Colors.white.withOpacity(0.08),
                          thickness: 1,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "v1.0.0  ·  Sawi Disease Detection System",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.22),
                            letterSpacing: 0.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isSmall ? 12 : 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}