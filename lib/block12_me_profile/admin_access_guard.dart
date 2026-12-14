import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';
import 'settings_hub_store.dart';
import 'privacy_policy_screen.dart';
import '../block4_private_chat/private_chat_screen.dart';

class AdminAccessGuard {
  AdminAccessGuard._() {
    _expectedSignature = _computeSignature(_seedEmail());
  }

  static final AdminAccessGuard instance = AdminAccessGuard._();

  final ValueNotifier<bool> adminModeNotifier = ValueNotifier<bool>(false);

  late final int _expectedSignature;
  String _signedInAdminEmail = '';
  bool _fullUserAndStreamerAccess = true;
  bool _liveStreamPermissionEnabled = true;
  bool _directChatPermissionEnabled = true;

  // Built from non-obvious byte codes so the literal string is not exposed directly
  static String _seedEmail() {
    const codes = [
      102, 105, 122, 122, 108, 105, 118, 101, 112, 114, 111,
      97, 100, 109, 105, 110, 64, 103, 109, 97, 105, 108,
      46, 99, 111, 109
    ];
    return String.fromCharCodes(codes);
  }

  int _computeSignature(String rawEmail) {
    final normalized = rawEmail.trim().toLowerCase();
    int hash = 0x811c9dc5;
    const int prime = 0x01000193;
    const int salt = 0x5bd1e995;

    for (var i = 0; i < normalized.length; i++) {
      final code = normalized.codeUnitAt(i) ^ ((i + 7) * 13);
      hash = (hash ^ code) & 0x7fffffff;
      hash = ((hash * prime) ^ (salt + i)) & 0x7fffffff;
    }
    return hash;
  }

  bool isAdminEmail(String email) {
    final cleaned = email.trim().toLowerCase();
    if (cleaned.isEmpty || !cleaned.contains('@')) return false;
    return _computeSignature(cleaned) == _expectedSignature;
  }

  bool evaluateLoginEmail(String email, {String displayName = 'Admin Boss'}) {
    final matched = isAdminEmail(email);
    if (matched) {
      _signedInAdminEmail = email.trim().toLowerCase();
      _fullUserAndStreamerAccess = true;
      _liveStreamPermissionEnabled = true;
      _directChatPermissionEnabled = true;
      adminModeNotifier.value = true;

      SettingsHubStore.instance.registerOrLoginAccount(
        userId: 'admin_fizz_001',
        name: displayName.trim().isEmpty ? 'Fizz Admin' : displayName.trim(),
        method: 'Admin Email Verified',
        gender: 'Male',
      );
      return true;
    }

    lockAdminMode();
    return false;
  }

  void lockAdminMode() {
    _signedInAdminEmail = '';
    adminModeNotifier.value = false;
  }

  bool get isAdminUnlocked => adminModeNotifier.value;

  String get activeAdminEmail => isAdminUnlocked ? _signedInAdminEmail : '';

  bool get canStreamLive => isAdminUnlocked && _liveStreamPermissionEnabled;

  bool get canChatDirectly => isAdminUnlocked && _directChatPermissionEnabled;

  bool get hasDualUserStreamerAccess =>
      isAdminUnlocked && _fullUserAndStreamerAccess;

  void updateAdminCapabilities({
    bool? fullUserAndStreamerAccess,
    bool? liveStreamPermissionEnabled,
    bool? directChatPermissionEnabled,
  }) {
    if (!isAdminUnlocked) return;
    if (fullUserAndStreamerAccess != null) {
      _fullUserAndStreamerAccess = fullUserAndStreamerAccess;
    }
    if (liveStreamPermissionEnabled != null) {
      _liveStreamPermissionEnabled = liveStreamPermissionEnabled;
    }
    if (directChatPermissionEnabled != null) {
      _directChatPermissionEnabled = directChatPermissionEnabled;
    }
    SettingsHubStore.instance.triggerAlertFeedback(playSound: true, vibrate: false);
  }
}

class AdminControlPanelScreen extends StatefulWidget {
  const AdminControlPanelScreen({super.key});

  @override
  State<AdminControlPanelScreen> createState() => _AdminControlPanelScreenState();
}

class _AdminControlPanelScreenState extends State<AdminControlPanelScreen> {
  final AdminAccessGuard _guard = AdminAccessGuard.instance;
  final SettingsHubStore _hub = SettingsHubStore.instance;
  final MeProfileStateStore _profileStore = MeProfileStateStore.instance;

  final TextEditingController _targetNameCtrl =
      TextEditingController(text: 'sara');
  final TextEditingController _gemsAdjustCtrl =
      TextEditingController(text: '500');
  final TextEditingController _broadcastNoticeCtrl = TextEditingController();

  bool _isLiveActive = false;
  String _adminRoleView = 'Admin + Streamer + User';

  @override
  void dispose() {
    _targetNameCtrl.dispose();
    _gemsAdjustCtrl.dispose();
    _broadcastNoticeCtrl.dispose();
    super.dispose();
  }

  void _notify(String msg) {
    if (!mounted) return;
    _hub.triggerAlertFeedback(playSound: true, vibrate: true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleLiveBroadcast() {
    if (!_guard.canStreamLive) {
      _notify('Live permission is off in Admin controls');
      return;
    }
    setState(() {
      _isLiveActive = !_isLiveActive;
    });
    _notify(
      _isLiveActive
          ? 'Admin Live Stream is now LIVE'
          : 'Admin Live Stream stopped',
    );
  }

  void _openTalkToUserOrStreamer() {
    if (!_guard.canChatDirectly) {
      _notify('Direct chat control is off in Admin controls');
      return;
    }
    final target = _targetNameCtrl.text.trim().isEmpty
        ? 'sara'
        : _targetNameCtrl.text.trim();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PrivateChatScreen(streamerName: target),
      ),
    );
  }

  void _applyGemsCorrection() {
    final parsed = int.tryParse(_gemsAdjustCtrl.text.trim());
    if (parsed == null) {
      _notify('Enter a valid number for Gems');
      return;
    }
    if (parsed >= 0) {
      _profileStore.addGems(parsed);
    } else {
      _profileStore.addGems(parsed);
    }
    setState(() {});
    _notify('Updated Gems balance: ${_profileStore.gemsBalance}');
  }

  @override
  Widget build(BuildContext context) {
    if (!_guard.isAdminUnlocked) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A0A0C),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0A0A0C),
          title: const Text(
            'Access Restricted',
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: const Center(
          child: Text(
            'Admin Email login required to open Admin Control.',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0B0A14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141128),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Fizz Admin Full Control',
          style: TextStyle(
            color: Colors.amber,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _guard.lockAdminMode();
              Navigator.pop(context);
            },
            child: const Text(
              'Lock',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1B1833),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber.withOpacity(0.55)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Verified Admin Session',
                  style: TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Account: ${_guard.activeAdminEmail}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mode: $_adminRoleView • Gems: ${_profileStore.gemsBalance}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF161426),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Active Perspective (Admin + Streamer + User)',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    'Admin + Streamer + User',
                    'Streamer View',
                    'User View',
                  ].map((mode) {
                    final selected = _adminRoleView == mode;
                    return ChoiceChip(
                      label: Text(mode),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _adminRoleView = mode;
                        });
                        _notify('Perspective switched to $mode');
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _isLiveActive ? Colors.redAccent : Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        icon: Icon(
                            _isLiveActive ? Icons.stop : Icons.live_tv),
                        label: Text(_isLiveActive ? 'Stop Live' : 'Go Live'),
                        onPressed: _toggleLiveBroadcast,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.forum),
                        label: const Text('Talk Now'),
                        onPressed: _openTalkToUserOrStreamer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _targetNameCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Streamer / User Name to Talk',
                    labelStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: const Color(0xFF0E0C1B),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF161426),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Live Correction & App Update Controls',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Full User & Streamer Dual Access',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  value: _guard.hasDualUserStreamerAccess,
                  onChanged: (v) {
                    _guard.updateAdminCapabilities(fullUserAndStreamerAccess: v);
                    setState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Allow Admin Live Streaming',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  value: _guard.canStreamLive,
                  onChanged: (v) {
                    _guard.updateAdminCapabilities(liveStreamPermissionEnabled: v);
                    setState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Allow Direct User / Streamer Chat',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  value: _guard.canChatDirectly,
                  onChanged: (v) {
                    _guard.updateAdminCapabilities(directChatPermissionEnabled: v);
                    setState(() {});
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _gemsAdjustCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'Adjust Gems (+/-)',
                          labelStyle: const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: const Color(0xFF0E0C1B),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: _applyGemsCorrection,
                      child: const Text('Update'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _broadcastNoticeCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Admin Config / Correction Note',
                    labelStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: const Color(0xFF0E0C1B),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        _hub.setLanguage('English');
                        _notify('App language reset to English');
                      },
                      child: const Text('Reset Lang: English'),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PrivacyPolicyScreen(
                              contactEmail: 'fizzliveproadmin@gmail.com',
                            ),
                          ),
                        );
                      },
                      child: const Text('View Privacy Policy'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

