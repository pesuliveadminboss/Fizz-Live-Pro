import 'package:flutter/material.dart';
import 'streamer_profile_model.dart';
import '../block4_private_chat/private_chat_screen.dart';
import '../block12_me_profile/settings_hub_store.dart';

class StreamerProfileScreen extends StatefulWidget {
  final StreamerProfileModel streamer;

  const StreamerProfileScreen({
    super.key,
    required this.streamer,
  });

  @override
  State<StreamerProfileScreen> createState() => _StreamerProfileScreenState();
}

class _StreamerProfileScreenState extends State<StreamerProfileScreen> {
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

  String _profileKey() {
    final name = widget.streamer.name.trim();
    if (name.isNotEmpty) return name;
    final id = widget.streamer.id.trim();
    return id.isNotEmpty ? id : 'streamer_profile';
  }

  void _toggleFavoriteHeart() {
    final key = _profileKey();
    _hub.toggleFavorite(key);
    _hub.triggerAlertFeedback(playSound: true, vibrate: true);
    final isFav = _hub.activeFavoriteIds.contains(key);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFav
              ? 'Added $key to Favorites ♥ (${_hub.activeUserName})'
              : 'Removed $key from Favorites',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _toggleLike() {
    final key = _profileKey();
    _hub.toggleLike(key);
    _hub.triggerAlertFeedback(playSound: true, vibrate: false);
  }

  void _blockStreamer() {
    final key = _profileKey();
    final idVal = widget.streamer.id.trim().isNotEmpty
        ? widget.streamer.id.trim()
        : key;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B192B),
          title: Text(
            'Block $key?',
            style: const TextStyle(color: Colors.white, fontSize: 17),
          ),
          content: const Text(
            'This user will be added to your Blocklist automatically and hidden from your feed.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white60),
              ),
            ),
            TextButton(
              onPressed: () {
                _hub.blockUser(
                  id: idVal,
                  name: key,
                  reason: 'Blocked from profile',
                );
                _hub.triggerAlertFeedback(playSound: true, vibrate: true);
                Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$key added to Blocklist'),
                    duration: const Duration(seconds: 2),
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text(
                'Block',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.streamer;
    final key = _profileKey();
    final isFav = _hub.activeFavoriteIds.contains(key);
    final isLiked = _hub.activeLikedIds.contains(key);
    final blocked = _hub.isUserBlocked(key) || _hub.isUserBlocked(s.id);

    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF17142E),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          s.name,
          style: const TextStyle(color: Colors.white, fontSize: 17),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
              color: isLiked ? Colors.amber : Colors.white70,
            ),
            onPressed: _toggleLike,
          ),
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.pinkAccent : Colors.white70,
            ),
            onPressed: _toggleFavoriteHeart,
          ),
          PopupMenuButton<String>(
            color: const Color(0xFF1B192B),
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'block') {
                _blockStreamer();
              }
            },
            itemBuilder: (ctx) => const [
              PopupMenuItem<String>(
                value: 'block',
                child: Text(
                  'Block User',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (blocked)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.redAccent),
              ),
              child: const Text(
                'Blocked — hidden from feed & listed in Settings -> Blocklist.',
                style: TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF1B192B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: const Color(0xFF6366F1),
                      child: Text(
                        s.name.isNotEmpty ? s.name[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.name}, ${s.age}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${s.flag} ${s.country} • ${s.status}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Language: ${s.language}',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  s.intro,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Text(
                  'Synced with account: ${_hub.activeUserName} (${_hub.activeUserId})',
                  style: const TextStyle(color: Colors.amber, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  icon: const Icon(Icons.chat),
                  label: const Text('Private Chat'),
                  onPressed: () {
                    _hub.triggerAlertFeedback(playSound: true, vibrate: false);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PrivateChatScreen(
                          streamerName: s.name,
                          streamerProfile: s,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFav ? Colors.pinkAccent : Colors.white12,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                ),
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                label: Text(isFav ? 'Saved ♥' : 'Favorite'),
                onPressed: _toggleFavoriteHeart,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
