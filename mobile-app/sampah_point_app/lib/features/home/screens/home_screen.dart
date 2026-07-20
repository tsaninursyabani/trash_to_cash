import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:sampah_point_app/features/auth/models/user_model.dart'; // pastikan path sesuai
import 'package:sampah_point_app/features/transaksi/presentation/screens/tukar_sampah_dan_point_tab_screen.dart';
import '../widgets/point_card.dart'; // pastikan path sesuai
import 'package:sampah_point_app/features/transaksi/presentation/screens/tukar_sampah_screen.dart';
import 'package:sampah_point_app/features/transaksi/presentation/screens/tukar_point_screen.dart';
import 'package:sampah_point_app/features/transaksi/presentation/screens/riwayat_sampah_screen.dart';
import 'package:sampah_point_app/features/leaderboard/leaderboard_screen.dart';
import 'package:sampah_point_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/services.dart';
// ==========================
// 🧩 Fungsi global untuk XP Card
// ==========================

import 'package:flutter/material.dart';

Widget buildXPCard(BuildContext context, User? user) {
  final xp = user?.xp ?? 0;
  final progress = (user?.progress ?? 0).toDouble() / 100;
  final level = user?.level ?? 'Belum ada level';
  final nextLevel = user?.nextLevel ?? '-';
  final name = user?.name ?? 'Pengguna';
  final uid = user?.uid ?? '-';
  final earnedBadges = user?.earnedBadges ?? [];

  Map<String, dynamic>? latestBadge;
  if (earnedBadges.isNotEmpty) {
    latestBadge = earnedBadges.reduce((a, b) => (a['id'] > b['id']) ? a : b);
  }

  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: LinearGradient(
        colors: [
          Colors.white.withOpacity(0.45),
          Colors.green.shade100.withOpacity(0.25),
          Colors.tealAccent.shade100.withOpacity(0.1),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.greenAccent.withOpacity(0.15),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
      ],
      border: Border.all(
        color: Colors.white.withOpacity(0.5),
        width: 1.2,
      ),
      backgroundBlendMode: BlendMode.overlay,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 👋 Header & Level
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFF4CAF50),
                          Color(0xFF81C784),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Text(
                        'Halo, $name 👋',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        Text(
                          'UID: $uid',

                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                            letterSpacing: 0.3,
                          ),
                        ),

                        const SizedBox(width: 6),

                        InkWell(

                          borderRadius: BorderRadius.circular(20),

                          onTap: () async {

                            await Clipboard.setData(
                              ClipboardData(text: uid),
                            );

                            ScaffoldMessenger.of(context).showSnackBar(

                              const SnackBar(
                                content: Text(
                                  'UID berhasil disalin',
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },

                          child: Container(

                            padding: const EdgeInsets.all(4),

                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),

                            child: const Icon(
                              Icons.copy_rounded,
                              size: 14,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.greenAccent.withOpacity(0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.military_tech_rounded,
                      size: 18, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(
                    'Level $level',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Senang melihatmu kembali!',
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),

        // ⚡ XP Progress Bar
        Stack(
          children: [
            Container(
              height: 18,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return Container(
                  height: 18,
                  width: (MediaQuery.of(context).size.width - 80) * value,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00E676),
                        Color(0xFFFFD54F),
                        Color(0xFFFF8A65),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orangeAccent.withOpacity(0.5),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'XP: $xp',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            Text(
              'Next: Level $nextLevel',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 🏅 Badge Section
        const Text(
          'Lencana yang kamu raih 🌟',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        if (earnedBadges.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: earnedBadges.map((badge) {
                final isLatest = latestBadge != null && badge['id'] == latestBadge['id'];
                final baseSize = 54.0;
                final latestSize = 64.0;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  margin: const EdgeInsets.only(right: 14),
                  transform: Matrix4.identity()..scale(isLatest ? 1.05 : 1.0),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.topRight,
                        children: [
                          Container(
                            width: isLatest ? latestSize : baseSize,
                            height: isLatest ? latestSize : baseSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: isLatest
                                    ? [Colors.orange, Colors.amberAccent]
                                    : [Colors.grey.shade200, Colors.grey.shade100],
                              ),
                              image: DecorationImage(
                                image: NetworkImage(badge['icon']),
                                fit: BoxFit.cover,
                              ),
                              boxShadow: [
                                if (isLatest)
                                  BoxShadow(
                                    color: Colors.amber.withOpacity(0.6),
                                    blurRadius: 14,
                                    spreadRadius: 2,
                                  ),
                              ],
                            ),
                          ),
                          if (isLatest)
                            const Positioned(
                              right: 0,
                              top: 0,
                              child: Icon(
                                Icons.star_rounded,
                                color: Colors.orangeAccent,
                                size: 18,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        badge['nama_badge'] ?? '',
                        style: TextStyle(
                          fontSize: isLatest ? 13 : 11,
                          fontWeight: isLatest ? FontWeight.bold : FontWeight.w500,
                          color: isLatest ? Colors.orangeAccent : Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          )
        else
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade300,
                      Colors.grey.shade200,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: Colors.grey,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Belum ada lencana\nAyo raih badge pertamamu!',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

// ==========================
// 🏠 Konten utama Home Tab
// ==========================
class HomeMainContent extends StatelessWidget {
  const HomeMainContent({Key? key}) : super(key: key);

  Future<void> _refresh(BuildContext context) async {
    final authProv = context.read<AuthProvider>();
    await authProv.fetchUserProfile();
    await authProv.fetchUserProgress();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isLoading && auth.user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildXPCard(context, auth.user),
            const SizedBox(height: 24),
            PointCard(points: auth.user?.points ?? 0),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ==========================
// 🌐 HomeScreen dengan BottomNavigation
// ==========================
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// Paste ganti seluruh _HomeScreenState (kelas State) dengan yang ini:

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isRefreshing = false;
  late final PageController _pageController;

  // animation controllers
  late final AnimationController _refreshController; // rotation
  late final AnimationController _navAppearController; // appear bottom nav

  // NEW: page notifier + listener to safely observe page offset
  late final ValueNotifier<double> _pageNotifier;
  late final VoidCallback _pageListener;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);

    _refreshController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _navAppearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // initialize page notifier with initial page
    _pageNotifier = ValueNotifier<double>(_currentIndex.toDouble());

    // define listener separately so we can remove it on dispose
    _pageListener = () {
      if (_pageController.hasClients) {
        // .page may be null if not laid out yet, fallback to initialPage
        final p = _pageController.page ?? _pageController.initialPage.toDouble();
        _pageNotifier.value = p;
      }
    };

    // attach listener
    _pageController.addListener(_pageListener);

    // play entrance animation for bottom nav
    _navAppearController.forward();
  }

  @override
  void dispose() {
    // remove listener and dispose notifier
    _pageController.removeListener(_pageListener);
    _pageNotifier.dispose();

    _pageController.dispose();
    _refreshController.dispose();
    _navAppearController.dispose();
    super.dispose();
  }

  final List<Widget> _pages = [
    const HomeMainContent(),
    // const TukarSampahScreen(),
    // const TukarPointScreen(),
    const TukarSampahDanPointScreen(),
    const SizedBox.expand(
      child: RiwayatSampahScreen(),
    ),
    const LeaderboardScreen(),
    const ProfileScreen(),
  ];

  Future<void> _loadUserData() async {
    setState(() => _isRefreshing = true);
    _refreshController.repeat(); // start rotation
    final authProv = context.read<AuthProvider>();
    try {
      await authProv.fetchUserProfile();
      await authProv.fetchUserProgress();
    } finally {
      _refreshController.stop();
      _refreshController.reset();
      setState(() => _isRefreshing = false);
    }
  }

  // iOS green premium
  static const Color _iosGreen = Color(0xFF32D74B);

  // bottom nav items data
  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.home, label: 'Home'),
    // _NavItem(icon: Icons.recycling, label: 'Trash'),
    // _NavItem(icon: Icons.monetization_on, label: 'Poin'),
    _NavItem(icon: Icons.swap_calls, label: 'Exchange'),
    _NavItem(icon: Icons.history, label: 'History'),
    _NavItem(icon: Icons.emoji_events, label: 'Leaderboard'),
    _NavItem(icon: Icons.person, label: 'Profil'),
  ];

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(index,
        duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
  }

  // small helper to build frosted appbar (unchanged)
  Widget _buildFrostedAppBar(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(22),
        bottomRight: Radius.circular(22),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0), // medium blur
        child: Container(
          padding: const EdgeInsets.only(top: 42, bottom: 12),
          decoration: BoxDecoration(
            // semi-transparent gradient frosted
            gradient: LinearGradient(
              colors: [
                const Color.fromARGB(255, 255, 255, 255).withOpacity(0.15),
                Colors.white.withOpacity(0.06),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border(
              bottom: BorderSide(color: Colors.black.withOpacity(0.02)),
            ),
          ),
          child: SafeArea(
            bottom: false,

            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
              ),

              child: Row(

                children: [

                  // SPACER KIRI
                  const SizedBox(
                    width: 34,
                  ),

                  // TITLE
                  Expanded(

                    child: Center(

                      child: RichText(

                        text: TextSpan(

                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            color: Colors.black87,
                          ),

                          children: [

                            const TextSpan(
                              text: 'Trash',
                            ),

                            TextSpan(
                              text: '2',
                              style: TextStyle(
                                color: _iosGreen,
                              ),
                            ),

                            const TextSpan(
                              text: 'Cash',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // REFRESH BUTTON
                  RotationTransition(

                    turns: _refreshController,

                    child: GestureDetector(

                      onTap:
                          _isRefreshing
                              ? null
                              : _loadUserData,

                      child: Container(

                        margin:
                            const EdgeInsets.only(
                          right: 2,
                        ),

                        padding:
                            const EdgeInsets.all(6),

                        decoration: BoxDecoration(

                          color: Colors.white,
                          shape: BoxShape.circle,

                          boxShadow: [

                            BoxShadow(
                              color:
                                  Colors.black.withOpacity(
                                0.06,
                              ),

                              blurRadius: 6,

                              offset:
                                  const Offset(0, 3),
                            ),
                          ],
                        ),

                        child: _isRefreshing

                            ? const SizedBox(
                                height: 22,
                                width: 22,

                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )

                            : Icon(
                                Icons.refresh,
                                color: Colors.black87,
                                size: 22,
                              ),
                      ),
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

  // custom floating bottom nav (unchanged)
  Widget _buildFloatingBottomNav(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final navWidth = width - 32; // horizontal margin

    return FadeTransition(
      opacity:
          CurvedAnimation(parent: _navAppearController, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: _navAppearController, curve: Curves.easeOut)),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            // 🔽 kurangi margin vertical agar tidak overflow
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            width: navWidth,
            // 🔽 padding lebih kecil
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(36), // sedikit lebih kecil
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: _iosGreen.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (i) {
                final item = _navItems[i];
                final isActive = i == _currentIndex;
                return _NavButton(
                  icon: item.icon,
                  label: item.label,
                  active: isActive,
                  activeColor: _iosGreen,
                  onTap: () => _onNavTap(i),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
  // UPDATED: wrap page in ValueListenableBuilder that watches _pageNotifier
  Widget _pageItemBuilder(Widget child, int index) {
    return ValueListenableBuilder<double>(
      valueListenable: _pageNotifier,
      builder: (context, page, _) {
        final double diff = (page - index).abs();
        double value = 1 - (diff * 0.06);
        // clamp safely and ensure double type
        value = (value.clamp(0.94, 1.0) as double);
        return Transform.scale(scale: value, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // scaffold body with stack so bottom nav floats
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF4FCF7), Color(0xFFF1F8E9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  _buildFrostedAppBar(context),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(36),
                        bottomRight: Radius.circular(36),
                      ),
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _pages.length,
                        onPageChanged: (index) => setState(() => _currentIndex = index),
                        itemBuilder: (ctx, idx) => _pageItemBuilder(_pages[idx], idx),
                      ),
                    ),
                  ),                  
                  const SizedBox(height: 80),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildFloatingBottomNav(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Simple data container for nav
class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _NavButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _NavButton({
    Key? key,
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  }) : super(key: key);

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: widget.active ? 1.0 : 0.0,
    );
    _scale = Tween<double>(begin: 1.0, end: 1.14).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _glow = Tween<double>(begin: 0.0, end: 12.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didUpdateWidget(covariant _NavButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorActive = widget.activeColor;
    final isActive = widget.active;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isActive ? colorActive.withOpacity(0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                if (isActive)
                  BoxShadow(
                    color: colorActive.withOpacity(0.25),
                    blurRadius: _glow.value,
                    spreadRadius: _glow.value * 0.08,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.scale(
                  scale: _scale.value,
                  child: Icon(
                    widget.icon,
                    size: 22, // 🔽 sedikit lebih kecil
                    color: isActive ? colorActive : Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 4), // 🔽 jarak teks diperkecil
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    fontSize: 11, // 🔽 font sedikit lebih kecil
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? colorActive : Colors.grey.shade600,
                    letterSpacing: 0.1,
                  ),
                  child: Text(widget.label),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
