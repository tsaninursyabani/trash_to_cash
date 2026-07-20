import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:sampah_point_app/features/leaderboard/historySeason_screen.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({Key? key}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  Timer? _refreshTimer;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    authProvider.fetchLeaderboard();
    authProvider.fetchSeasonInfo();

    authProvider.fetchSeasonStats();
    authProvider.fetchMyLeaderboard();

    // refresh data tiap 60 detik (tetap)
    _refreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      authProvider.fetchLeaderboard(forceRefresh: true);
      authProvider.fetchSeasonInfo();
      authProvider.fetchSeasonStats();
      authProvider.fetchMyLeaderboard();
    });

    // 🔥 countdown realtime tiap detik (HANYA UI)
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  // --- Helpers untuk UI modern ---
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 16, bottom: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2BB673), Color(0xFF0F9D58)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, size: 28, color: Colors.white),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Leaderboard Musim Ini',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Bersaing, kumpulkan XP, dan raih puncak!',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeasonCard(Map<String, dynamic> seasonInfo) {
    final startDate = DateTime.parse(
      seasonInfo['data']['start_date'].replaceAll(' ', 'T'),
    );

    final endDate = DateTime.parse(
      seasonInfo['data']['end_date'].replaceAll(' ', 'T'),
    );

    final now = DateTime.now();
    final difference = endDate.difference(now);

    final isEnded = difference.isNegative;

    final days = isEnded ? 0 : difference.inDays;
    final hours = isEnded ? 0 : difference.inHours % 24;
    final minutes = isEnded ? 0 : difference.inMinutes % 60;
    final seconds = isEnded ? 0 : difference.inSeconds % 60;

    // progress (0 - 1)
    final totalDuration = endDate.difference(startDate).inSeconds;
    final elapsed = now.difference(startDate).inSeconds;
    final progress = totalDuration == 0
        ? 0.0
        : (elapsed / totalDuration).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF9BE7B8), Color(0xFF2BB673)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.shade900.withOpacity(0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: const Icon(Icons.timer, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    isEnded
                        ? 'Season telah berakhir'
                        : 'Reset Season berikutnya:\n'
                          '$days hari $hours jam $minutes menit $seconds detik',
                    style: const TextStyle(
                      color: Color.fromARGB(255, 65, 224, 65),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                SizedBox(
                  width: 48,
                  height: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.greenAccent,
                        ),
                      ),
                      const Icon(Icons.refresh, size: 18, color: Colors.white70),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoriBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SeasonHistoryScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEDF8F3), Color(0xFFDFF5E9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade100),
            ),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.orange.shade600,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: const Icon(Icons.history, color: Colors.white),
                ),
                const SizedBox(width: 14),

                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Lihat Riwayat Season\n',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        TextSpan(
                          text: 'Cek pemenang dan histori leaderboard sebelumnya.',
                          style: TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTop3(List<dynamic> leaderboard) {
    // Ensure we take up to 3 users
    final top = leaderboard.length >= 3 ? leaderboard.sublist(0, 3) : leaderboard;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // second place (left)
          if (top.length > 1)
            Expanded(child: _buildTopCard(top[1], rankStyle: _RankStyle.silver)),
          if (top.length > 1) const SizedBox(width: 8),

          // first place (center, larger)
          if (top.isNotEmpty)
            Expanded(
              flex: 2,
              child: _buildTopCard(top[0], rankStyle: _RankStyle.gold, isCenter: true),
            ),
          if (top.length > 2) const SizedBox(width: 8),

          // third place (right)
          if (top.length > 2)
            Expanded(child: _buildTopCard(top[2], rankStyle: _RankStyle.bronze)),
        ],
      ),
    );
  }

  Widget _buildTopCard(dynamic user, {required _RankStyle rankStyle, bool isCenter = false}) {
    final color = rankStyle == _RankStyle.gold
        ? const Color(0xFFFFD87D)
        : rankStyle == _RankStyle.silver
            ? const Color(0xFFE6EEF3)
            : const Color(0xFFD6A77A);

    final shadowColor = rankStyle == _RankStyle.gold
        ? Colors.amber.shade900.withOpacity(0.12)
        : rankStyle == _RankStyle.silver
            ? Colors.grey.shade700.withOpacity(0.08)
            : Colors.brown.shade700.withOpacity(0.08);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      padding: EdgeInsets.symmetric(vertical: isCenter ? 14 : 10, horizontal: 12),
      decoration: BoxDecoration(
        gradient: isCenter
            ? LinearGradient(colors: [Colors.green.shade600, Colors.green.shade400])
            : null,
        color: isCenter ? null : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: shadowColor, blurRadius: 10, offset: const Offset(0, 6))
        ],
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              CircleAvatar(
                radius: isCenter ? 30 : 24,
                backgroundColor: isCenter ? Colors.white : color,
                child: isCenter
                    ? Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [Colors.yellow.shade300, Colors.orange.shade700]),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: const Icon(Icons.emoji_events, color: Colors.white, size: 22),
                      )
                    : Text(
                        '#${user['rank']}',
                        style: TextStyle(
                          color: rankStyle == _RankStyle.silver ? Colors.black87 : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              // crown for rank 1
              if (user['rank'] == 1)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFE082), Color(0xFFFFB300)],
                      ),
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
                    ),
                    child: const Icon(Icons.emoji_events, size: 14, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            user['nama'],
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isCenter ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user['level'] ?? '',
            style: TextStyle(
              color: isCenter ? Colors.white70 : Colors.black54,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
            decoration: BoxDecoration(
              color: isCenter ? Colors.white24 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${user['xp']} XP',
              style: TextStyle(
                color: isCenter ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardTile(dynamic user) {
    final isTopThree = user['rank'] <= 3;
    final bgColor = isTopThree ? Colors.white.withOpacity(0.02) : Colors.white;
    final avatarBg = user['rank'] <= 3
        ? (user['rank'] == 1 ? Colors.amber[700] : user['rank'] == 2 ? Colors.grey[300] : Colors.brown[300])
        : Colors.grey[300];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        tileColor: bgColor,
        onTap: () {
          // keep behavior minimal; don't alter core logic
        },
        leading: CircleAvatar(
          backgroundColor: avatarBg,
          child: Text(
            '#${user['rank']}',
            style: TextStyle(
              color: user['rank'] <= 3 ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          user['nama'],
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(user['level'] ?? ''),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${user['xp']} XP', style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final leaderboard = authProvider.leaderboard;
    final currentUser = authProvider.currentUserRank;
    final seasonInfo = authProvider.seasonInfo;

    if (authProvider.isLoading && leaderboard.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6FBF6),
      body: Column(
        children: [
          // Header
          _buildHeader(),

          // Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await authProvider.fetchLeaderboard(forceRefresh: true);
                await authProvider.fetchSeasonInfo();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 14),

                  // Season card
                  if (seasonInfo != null) _buildSeasonCard(seasonInfo),
                  const SizedBox(height: 10),

                  // Promo
                  _buildHistoriBar(),

                  const SizedBox(height: 6),

                  // Current user (sticky style)
                  if (currentUser != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Card(
                        color: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green.shade700,
                            child: Text(
                              '#${currentUser['rank']}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            currentUser['nama'],
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(currentUser['level'] ?? ''),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${currentUser['xp']} XP', style: const TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              const Text('Posisimu', style: TextStyle(fontSize: 11, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Top 3 showcase
                  if (leaderboard.isNotEmpty) ...[
                    _buildTop3(leaderboard),
                    const SizedBox(height: 8),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Peringkat Teratas',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],

                  // Leaderboard list (from rank 1...n)
                  ...leaderboard.map((user) => _buildLeaderboardTile(user)),

                  const SizedBox(height: 18),
                  Center(
                    child: Text(
                      'Terakhir diperbarui: ${authProvider.lastFetchTimeString}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _RankStyle { gold, silver, bronze }
