import 'package:flutter/material.dart';
import '../block1_auth_onboarding/login_auth_screen.dart';
import 'hot_and_live_container_tab.dart';
import 'streamer_model_data.dart';
import '../block9_follow_tab/follow_container_hub_screen.dart';
import '../block11_games/games_hub_screen.dart';
import '../block4_private_chat/chat_sync_store.dart';
import '../block4_private_chat/private_chat_screen.dart';

class MainShellNavigation extends StatefulWidget {
  const MainShellNavigation({super.key});

  @override
  State<MainShellNavigation> createState() => _MainShellNavigationState();
}

class _MainShellNavigationState extends State<MainShellNavigation> {
  int _currentIndex = 0;

  List<StreamerItem> _messagesStreamers() {
    return [
      StreamerItem(
        id: '1',
        name: 'sara',
        country: 'Egypt',
        flag: '🇪🇬',
        age: 23,
        status: 'live',
        intro: 'Live streaming star',
        language: 'Arabic, English',
        avatarUrl: '',
      ),
      StreamerItem(
        id: '2',
        name: 'maya',
        country: 'India',
        flag: '🇮🇳',
        age: 22,
        status: 'live',
        intro: 'Music & fun chats',
        language: 'Tamil, English',
        avatarUrl: '',
      ),
      StreamerItem(
        id: '3',
        name: 'lina',
        country: 'UAE',
        flag: '🇦🇪',
        age: 24,
        status: 'online',
        intro: 'Always happy to chat',
        language: 'Arabic, English',
        avatarUrl: '',
      ),
    ];
  }

  Widget _buildMessagesTab(BuildContext context) {
    final streamers = _messagesStreamers();

    return Container(
      color: const Color(0xFF121026),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Text(
              'Messages',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: streamers.length,
              separatorBuilder: (_, __) => const Divider(
                color: Colors.white10,
                height: 1,
                indent: 76,
              ),
              itemBuilder: (context, index) {
                final item = streamers[index];
                final notifier = ChatSyncStore.instance.threadNotifierFor(item.name);

                return ValueListenableBuilder(
                  valueListenable: notifier,
                  builder: (context, _, __) {
                    final preview = ChatSyncStore.instance.lastMessagePreview(item.name);

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFF1D1B36),
                        backgroundImage: item.avatarUrl.isNotEmpty
                            ? NetworkImage(item.avatarUrl)
                            : null,
                        child: item.avatarUrl.isEmpty
                            ? const Icon(Icons.person, color: Colors.white)
                            : null,
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.flag,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.white38,
                      ),
                      onTap: () async {
                        final profile = ChatSyncStore.instance.profileFromStreamer(item);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PrivateChatScreen(
                              streamerName: item.name,
                              streamerProfile: profile,
                            ),
                          ),
                        );
                        if (mounted) {
                          setState(() {});
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFemaleStreamer = (GlobalAuthRegistry.userGender == 'Female');

    final List<Widget> pages = [
      const HotAndLiveContainerTab(),
      const FollowContainerHubScreen(),
      if (isFemaleStreamer)
        const Center(
          child: Text(
            'Go Live Screen',
            style: TextStyle(color: Colors.white),
          ),
        ),
      const GamesHubScreen(),
      _buildMessagesTab(context),
      const Center(
        child: Text(
          'Me Profile Screen',
          style: TextStyle(color: Colors.white),
        ),
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1D1B36),
        selectedItemColor: const Color(0xFFF97316),
        unselectedItemColor: Colors.white54,
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (val) => setState(() => _currentIndex = val),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.thumb_up), label: 'For You'),
          const BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Follow'),
          if (isFemaleStreamer)
            const BottomNavigationBarItem(
              icon: Icon(Icons.live_tv, color: Colors.pinkAccent),
              label: 'Go Live',
            ),
          const BottomNavigationBarItem(icon: Icon(Icons.games), label: 'Game'),
          const BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Messages'),
          const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
        ],
      ),
    );
  }
}
