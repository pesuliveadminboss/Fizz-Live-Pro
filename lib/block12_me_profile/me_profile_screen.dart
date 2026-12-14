import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';
import 'me_profile_header_cards.dart';
import 'me_profile_action_grid.dart';
import 'profile_avatar_frame_widget.dart';
import 'user_streamer_profile_detail_screen.dart';
import 'likes_stats_screen.dart';
import 'my_gems_and_recharge_screen.dart';
import 'beans_center_income_screen.dart';
import 'svip_screen.dart';
import 'my_level_screen.dart';
import 'my_bag_screen.dart';
import 'signin_and_reward_screen.dart';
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

  @override
  Widget build(BuildContext context) {
    final displayName = _hub.activeUserName.trim().isNotEmpty
        ? _hub.activeUserName
        : _store.userName;
    final displayId = _hub.activeUserId.trim().isNotEmpty
        ? _hub.activeUserId
        : _store.userId;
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
                    onTap: () => _openRoute(const UserStreamerProfileDetailScreen()),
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
                          'ID: $displayId • ${_hub.activeLoginMethod}',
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
          MeProfileHeaderCards(
            gemsBalance: _store.gemsBalance,
            beansBalance: _store.beansBalance,
            hasMonthlyCard: _store.hasMonthlyCard,
            onGemsTap: () => _openRoute(const MyGemsAndRechargeScreen()),
            onMonthlyCardTap: () => _openRoute(
              const MyGemsAndRechargeScreen(focusMonthlyCard: true),
            ),
            onBeansTap: () => _openRoute(const BeansCenterIncomeScreen()),
          ),
          const SizedBox(height: 14),
          MeProfileActionGrid(
            onLikesTap: () => _openRoute(const LikesStatsScreen()),
            onSvipTap: () => _openRoute(const SvipScreen()),
            onLevelTap: () => _openRoute(const MyLevelScreen()),
            onBagTap: () => _openRoute(const MyBagScreen()),
            onSignInTap: () => _openRoute(const SignInAndRewardScreen()),
            onPaymentTap: () => _openRoute(const PaymentDetailsScreen()),
            onSettingsTap: () => _openRoute(const MeSettingsScreen()),
          ),
        ],
      ),
    );
  }
}
