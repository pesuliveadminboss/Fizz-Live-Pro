import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';

class SigninAndRewardScreen extends StatefulWidget {
  final int initialTabIndex;

  const SigninAndRewardScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<SigninAndRewardScreen> createState() => _SigninAndRewardScreenState();
}

class _SigninAndRewardScreenState extends State<SigninAndRewardScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;

  void _claimDaily() {
    _store.claimDailySignIn(rewardGems: 50);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Daily check-in claimed: +50 Gems!')),
    );
  }

  void _claimTaskReward(String title, int gems) {
    _store.addGems(gems);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$title claimed: +$gems Gems!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
      child: Scaffold(
        backgroundColor: const Color(0xFF121026),
        appBar: AppBar(
          backgroundColor: const Color(0xFF121026),
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text(
            'Sign-in & Reward',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          bottom: const TabBar(
            indicatorColor: Color(0xFFF97316),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: 'Sign-in'),
              Tab(text: 'Reward'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D1B36),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.event_available,
                        color: Colors.orange,
                        size: 38,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Daily Check-in Bonus',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Current Gems: ${_store.gemsBalance}',
                        style: const TextStyle(color: Colors.amber, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _store.isSignedInToday
                              ? Colors.grey
                              : const Color(0xFFF97316),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _store.isSignedInToday ? null : _claimDaily,
                        child: Text(
                          _store.isSignedInToday
                              ? 'Signed In Today'
                              : 'Claim +50 Gems',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildRewardTile('Watch Live Room (5 mins)', 30),
                const SizedBox(height: 10),
                _buildRewardTile('Send a Private Message', 20),
                const SizedBox(height: 10),
                _buildRewardTile('Customize Profile Frame', 40),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardTile(String title, int gems) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1B192B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const Icon(Icons.card_giftcard, color: Colors.tealAccent),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        subtitle: Text(
          'Reward: +$gems Gems',
          style: const TextStyle(color: Colors.amber, fontSize: 12),
        ),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
          ),
          onPressed: () => _claimTaskReward(title, gems),
          child: const Text('Claim'),
        ),
      ),
    );
  }
}
