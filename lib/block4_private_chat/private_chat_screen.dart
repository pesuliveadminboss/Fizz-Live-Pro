import 'package:flutter/material.dart';
import 'chat_sync_store.dart';
import '../block12_me_profile/settings_hub_store.dart';

class PrivateChatScreen extends StatefulWidget {
  final String streamerName;
  final dynamic streamerProfile;

  const PrivateChatScreen({
    super.key,
    this.streamerName = 'sara',
    this.streamerProfile,
  });

  @override
  State<PrivateChatScreen> createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<PrivateChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final SettingsHubStore _hub = SettingsHubStore.instance;
  final List _localMessages = [];

  @override
  void initState() {
    super.initState();
    _hub.stateRevision.addListener(_onHubChanged);
  }

  @override
  void dispose() {
    _hub.stateRevision.removeListener(_onHubChanged);
    _messageController.dispose();
    super.dispose();
  }

  void _onHubChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  dynamic _readProfileField(String fieldName) {
    final profile = widget.streamerProfile;
    if (profile == null) return null;
    if (profile is Map) {
      return profile[fieldName];
    }
    try {
      if (fieldName == 'name') return profile.name;
      if (fieldName == 'id') return profile.id;
    } catch (_) {}
    return null;
  }

  String _targetKey() {
    final pName = _readProfileField('name');
    if (pName != null && '$pName'.trim().isNotEmpty) {
      return '$pName'.trim();
    }
    return widget.streamerName.trim().isNotEmpty
        ? widget.streamerName.trim()
        : 'user_chat';
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final key = _targetKey();
    _localMessages.add({'fromMe': true, 'text': text});
    _messageController.clear();

    try {
      final notifier = ChatSyncStore.instance.threadNotifierFor(key);
      notifier.value = notifier.value + 1;
    } catch (_) {}

    _hub.triggerAlertFeedback(playSound: true, vibrate: false);
    setState(() {});
  }

  void _toggleFavoriteHeart() {
    final key = _targetKey();
    _hub.toggleFavorite(key);
    _hub.triggerAlertFeedback(playSound: true, vibrate: true);
    final isFav = _hub.activeFavoriteIds.contains(key);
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

  void _toggleLikeThumb() {
    final key = _targetKey();
    _hub.toggleLike(key);
    _hub.triggerAlertFeedback(playSound: true, vibrate: false);
  }

  void _blockCurrentUser() {
    final key = _targetKey();
    final rawId = _readProfileField('id');
    final idVal =
        rawId != null && '$rawId'.trim().isNotEmpty ? '$rawId'.trim() : key;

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
                  reason: 'Blocked from chat',
                );
                _hub.triggerAlertFeedback(playSound: true, vibrate: true);
                Navigator.pop(ctx);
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
    final key = _targetKey();
    final isFav = _hub.activeFavoriteIds.contains(key);
    final isLiked = _hub.activeLikedIds.contains(key);
    final blocked = _hub.isUserBlocked(key);

    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF17142E),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              key,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            Text(
              'Account: ${_hub.activeUserName}',
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
              color: isLiked ? Colors.amber : Colors.white70,
            ),
            onPressed: _toggleLikeThumb,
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
                _blockCurrentUser();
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
      body: Column(
        children: [
          if (blocked)
            Container(
              width: double.infinity,
              color: Colors.redAccent.withOpacity(0.18),
              padding: const EdgeInsets.all(10),
              child: const Text(
                'This user is in your Blocklist.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _localMessages.length,
              itemBuilder: (context, index) {
                final msg = _localMessages[index];
                final text = '${msg['text']}';
                return Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      text,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF1D1B36),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFFF97316),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 18),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
