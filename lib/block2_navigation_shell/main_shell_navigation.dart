import 'package:flutter/material.dart';
import '../block1_auth_onboarding/login_auth_screen.dart';
import 'hot_and_live_container_tab.dart';
import 'streamer_model_data.dart';
import '../block9_follow_tab/follow_container_hub_screen.dart';
import '../block11_games/games_hub_screen.dart';
import '../block4_private_chat/chat_sync_store.dart';
import '../block4_private_chat/private_chat_screen.dart';
import '../block12_me_profile/me_profile_screen.dart';
import '../block12_me_profile/settings_hub_store.dart';

class MainShellNavigation extends StatefulWidget {
  const MainShellNavigation({super.key});

  @override
  State<MainShellNavigation> createState() => _MainShellNavigationState();
}

class _MainShellNavigationState extends State<MainShellNavigation> {
  int _currentIndex = 0;
  final SettingsHubStore _hub = SettingsHubStore.instance;

  @override
  void initState() {
    super.initState();
    _hub.stateRevision.addListener(_onLanguageOrHubUpdated);
  }

  @override
  void dispose() {
    _hub.stateRevision.removeListener(_onLanguageOrHubUpdated);
    super.dispose();
  }

  void _onLanguageOrHubUpdated() {
    if (mounted) {
      setState(() {});
    }
  }

  List _messagesStreamers() {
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Text(
              _hub.tr('messages'),
              style: const TextStyle(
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
                final item = streamers[index] as StreamerItem;
                final notifier =
                    ChatSyncStore.instance.threadNotifierFor(item.name);

                return ValueListenableBuilder(
                  valueListenable: notifier,
                  builder: (context, _, __) {
                    final preview =
                        ChatSyncStore.instance.lastMessagePreview(item.name);

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: const CircleAvatar(
                        radius: 24,
                        backgroundColor: Color(0xFF6366F1),
                        child: Icon(Icons.person, color: Colors.white),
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
                        final profile =
                            ChatSyncStore.instance.profileFromStreamer(item);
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

    final List pages = [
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
      const MeProfileScreen(),
    ];

    final int safeIndex = _currentIndex.clamp(0, pages.length - 1);

    return Scaffold(
      body: SafeArea(child: pages[safeIndex] as Widget),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1D1B36),
        selectedItemColor: const Color(0xFFF97316),
        unselectedItemColor: Colors.white54,
        currentIndex: safeIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (val) => setState(() => _currentIndex = val),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.thumb_up),
            label: _hub.tr('for_you'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.people),
            label: _hub.tr('follow'),
          ),
          if (isFemaleStreamer)
            const BottomNavigationBarItem(
              icon: Icon(Icons.live_tv, color: Colors.pinkAccent),
              label: 'Go Live',
            ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.games),
            label: _hub.tr('game'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.message),
            label: _hub.tr('messages'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: _hub.tr('me'),
          ),
        ],
      ),
    );
  }
}

