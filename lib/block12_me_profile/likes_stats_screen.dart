import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';

class LikesStatsScreen extends StatelessWidget {
  final int initialTabIndex;

  const LikesStatsScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final store = MeProfileStateStore.instance;

    return DefaultTabController(
      length: 2,
      initialIndex: initialTabIndex.clamp(0, 1),
      child: Scaffold(
        backgroundColor: const Color(0xFF121026),
        appBar: AppBar(
          backgroundColor: const Color(0xFF121026),
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text(
            'Likes Overview',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          bottom: TabBar(
            indicatorColor: const Color(0xFFF97316),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: 'I Like (${store.iLikeCount})'),
              Tab(text: 'Like Me (${store.likeMeCount})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildStatList(
              title: 'Profiles You Liked',
              count: store.iLikeCount,
              accent: Colors.pinkAccent,
            ),
            _buildStatList(
              title: 'People Who Liked You',
              count: store.likeMeCount,
              accent: Colors.amber,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatList({
    required String title,
    required int count,
    required Color accent,
  }) {
    final sampleNames = ['sara', 'maya', 'lina', 'aisha', 'zoya'];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sampleNames.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1B36),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$count',
                  style: TextStyle(
                    color: accent,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }

        final name = sampleNames[index - 1];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF1B192B),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF2D2759),
              child: Text(
                name[0].toUpperCase(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            subtitle: const Text(
              'Active on Fizz Live',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            trailing: Icon(Icons.favorite, color: accent, size: 20),
          ),
        );
      },
    );
  }
}
