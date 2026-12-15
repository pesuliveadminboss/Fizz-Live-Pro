import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';
import 'profile_avatar_frame_widget.dart';
import 'user_streamer_profile_detail_screen.dart';
import 'likes_stats_screen.dart';
import 'my_gems_and_recharge_screen.dart';
import 'beans_center_income_screen.dart';
import 'svip_screen.dart';
import 'my_level_screen.dart';
import 'my_bag_screen.dart';
import 'payment_details_screen.dart';
import 'me_settings_screen.dart';
import 'settings_hub_store.dart';

class MeProfileScreen extends StatefulWidget {
  const MeProfileScreen({super.key});

  @override
  State<MeProfileScreen> createState() => _MeProfileScreenState();
}

class _MeProfileScreenState extends State<MeProfileScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;
  final SettingsHubStore _hub = SettingsHubStore.instance;
  bool _claimedTodayReward = false;

  @override
  void initState() {
    super.initState();
    _hub.stateRevision.addListener(_onHubChanged);
  }

  @override
  void dispose() {
    _hub.stateRevision.removeListener(_onHubChanged);
    super.dispose();
  }

  void _onHubChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Color _resolveIconStyleColor() {
    final current = _hub.selectedIconStyle.value;
    for (var i = 0; i < _hub.iconStyles.length; i++) {
      final item = _hub.iconStyles[i];
      if ('${item['name']}' == current) {
        final val = int.tryParse('${item['colorValue']}') ?? 0xFF8B5CF6;
        return Color(val);
      }
    }
    return const Color(0xFF8B5CF6);
  }

  Future<void> _openRoute(Widget page) async {
    _hub.triggerAlertFeedback(playSound: true, vibrate: true);
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _openDailySignInSheet() {
    _hub.triggerAlertFeedback(playSound: true, vibrate: true);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B192B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daily Sign-in & Rewards',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Check in daily to collect bonus Gems for live rooms and chat.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _claimedTodayReward
                              ? Colors.green
                              : Colors.amber,
                          foregroundColor: _claimedTodayReward
                              ? Colors.white
                              : Colors.black,
                        ),
                        onPressed: _claimedTodayReward
                            ? null
                            : () {
                                _store.addGems(100);
                                setState(() {
                                  _claimedTodayReward = true;
                                });
                                setModalState(() {});
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Claimed +100 daily Gems!'),
                                  ),
                                );
                              },
                        child: Text(
                          _claimedTodayReward
                              ? 'Already Claimed Today'
                              : 'Claim +100 Gems',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  Widget _buildWalletRow() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => _openRoute(const MyGemsAndRechargeScreen()),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1D1B36),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Gems',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_store.gemsBalance}',
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _store.hasMonthlyCard ? 'Monthly Card Active' : 'Recharge',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: () => _openRoute(const BeansCenterIncomeScreen()),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1D1B36),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Beans',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_store.beansBalance}',
                    style: const TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Income & Rewards',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickMenuCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1B192B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _hub.activeUserName.trim().isNotEmpty
        ? _hub.activeUserName
        : _store.userName;
    final displayId = _hub.activeUserId.trim().isNotEmpty
        ? _hub.activeUserId
        : _store.userId;
    final genderSymbol = _hub.activeGenderSymbol;
    final ageValue = _hub.activeAge;
    final countryValue = _hub.activeCountry.trim().isNotEmpty
        ? _hub.activeCountry
        : _store.regionText;
    final iconAccent = _resolveIconStyleColor();

    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1B192B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: iconAccent.withOpacity(0.55)),
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: () => _openRoute(const ProfileAvatarFrameScreen()),
                  child: ProfileAvatarWithFrame(
                    size: 64,
                    frameName: _store.selectedFrameName,
                    initials: displayName.isNotEmpty ? displayName[0] : 'C',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: InkWell(
                    onTap: () =>
                        _openRoute(const UserStreamerProfileDetailScreen()),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: $displayId • $genderSymbol $ageValue yrs • $countryValue',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: iconAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Icon: ${_hub.selectedIconStyle.value}',
                                style: TextStyle(
                                  color: iconAccent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '♥ ${_hub.activeFavoriteIds.length} • 👍 ${_hub.activeLikedIds.length}',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: Colors.white54),
                  onPressed: () =>
                      _openRoute(const UserStreamerProfileDetailScreen()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildWalletRow(),
          const SizedBox(height: 14),
          _buildQuickMenuCard(
            icon: Icons.favorite,
            iconColor: Colors.pinkAccent,
            title: 'Likes & Stats',
            onTap: () => _openRoute(const LikesStatsScreen()),
          ),
          _buildQuickMenuCard(
            icon: Icons.workspace_premium,
            iconColor: Colors.amber,
            title: 'SVIP',
            onTap: () => _openRoute(const SvipScreen()),
          ),
          _buildQuickMenuCard(
            icon: Icons.trending_up,
            iconColor: Colors.cyanAccent,
            title: 'My Level',
            onTap: () => _openRoute(const MyLevelScreen()),
          ),
          _buildQuickMenuCard(
            icon: Icons.backpack,
            iconColor: Colors.purpleAccent,
            title: 'My Bag',
            onTap: () => _openRoute(const MyBagScreen()),
          ),
          _buildQuickMenuCard(
            icon: Icons.card_giftcard,
            iconColor: Colors.orangeAccent,
            title: 'Daily Sign-in & Rewards',
            onTap: _openDailySignInSheet,
          ),
          _buildQuickMenuCard(
            icon: Icons.payment,
            iconColor: Colors.greenAccent,
            title: 'Payment Details',
            onTap: () => _openRoute(const PaymentDetailsScreen()),
          ),
          _buildQuickMenuCard(
            icon: Icons.settings,
            iconColor: Colors.amber,
            title: _hub.tr('settings'),
            onTap: () => _openRoute(const MeSettingsScreen()),
          ),
        ],
      ),
    );
  }
}
