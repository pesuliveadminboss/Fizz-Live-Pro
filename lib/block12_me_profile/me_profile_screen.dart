import 'package:flutter/material.dart';
import 'beans_center_income_screen.dart';
import 'likes_stats_screen.dart';
import 'me_profile_action_grid.dart';
import 'me_profile_header_cards.dart';
import 'me_profile_state_store.dart';
import 'me_settings_screen.dart';
import 'my_bag_screen.dart';
import 'my_gems_and_recharge_screen.dart';
import 'my_level_screen.dart';
import 'payment_details_screen.dart';
import 'profile_avatar_frame_widget.dart';
import 'signin_and_reward_screen.dart';
import 'svip_screen.dart';
import 'user_streamer_profile_detail_screen.dart';

class MeProfileScreen extends StatefulWidget {
  const MeProfileScreen({super.key});

  @override
  State<MeProfileScreen> createState() => _MeProfileScreenState();
}

class _MeProfileScreenState extends State<MeProfileScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;

  Future<void> _openRoute(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _handleSectionSelect(String title) {
    switch (title) {
      case 'Edit Profile':
        _openRoute(const UserStreamerProfileDetailScreen());
        break;
      case 'Avatar & Frame':
        _openRoute(const ProfileAvatarFrameScreen());
        break;
      case 'I Like':
        _openRoute(const LikesStatsScreen(initialTabIndex: 0));
        break;
      case 'Like Me':
        _openRoute(const LikesStatsScreen(initialTabIndex: 1));
        break;
      case 'My Gems & Recharge':
      case 'Gems Center':
        _openRoute(const MyGemsAndRechargeScreen(focusMonthlyCard: false));
        break;
      case 'Monthly Card':
        _openRoute(const MyGemsAndRechargeScreen(focusMonthlyCard: true));
        break;
      case 'Beans Center':
        _openRoute(const BeansCenterIncomeScreen());
        break;
      case 'SVIP':
        _openRoute(const SvipScreen());
        break;
      case 'My Bag':
        _openRoute(const MyBagScreen());
        break;
      case 'Payment details':
        _openRoute(const PaymentDetailsScreen());
        break;
      case 'My Level':
        _openRoute(const MyLevelScreen());
        break;
      case 'Sign-in':
        _openRoute(const SigninAndRewardScreen(initialTabIndex: 0));
        break;
      case 'Reward':
        _openRoute(const SigninAndRewardScreen(initialTabIndex: 1));
        break;
      case 'Settings':
        _openRoute(const MeSettingsScreen(initialSectionIndex: 0));
        break;
      case 'Feedback':
        _openRoute(const MeSettingsScreen(initialSectionIndex: 1));
        break;
      case 'Update':
        _openRoute(const MeSettingsScreen(initialSectionIndex: 2));
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title opened')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _store.revision,
      builder: (context, _, __) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1A1446),
                Color(0xFF121026),
                Color(0xFF0C0A1A),
              ],
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
            children: [
              MeProfileHeaderCards(
                store: _store,
                onSelectSection: _handleSectionSelect,
              ),
              const SizedBox(height: 10),
              MeProfileActionGrid(
                onSelectAction: _handleSectionSelect,
              ),
            ],
          ),
        );
      },
    );
  }
}
