import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';

class MeSettingsScreen extends StatefulWidget {
  final int initialSectionIndex;

  const MeSettingsScreen({
    super.key,
    this.initialSectionIndex = 0,
  });

  @override
  State<MeSettingsScreen> createState() => _MeSettingsScreenState();
}

class _MeSettingsScreenState extends State<MeSettingsScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;

  String _selectedLanguage = 'English';
  String _selectedIconStyle = 'Classic Neon';
  bool _notificationSound = true;
  bool _notificationVibration = true;
  String _cacheSizeLabel = '170.75 MB';

  final List _blockedUsers = [
    {'name': 'SpamUser_09', 'reason': 'Repeated messages'},
    {'name': 'FakeBot_21', 'reason': 'Unwanted calls'},
  ];

  final List _languages = [
    'English',
    'தமிழ் (Tamil)',
    'हिन्दी (Hindi)',
  ];

  final List _iconStyles = [
    'Classic Neon',
    'Royal Gold',
    'Cyber Purple',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialSectionIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.initialSectionIndex == 1) {
          _openBlocklistSheet();
        } else if (widget.initialSectionIndex == 2) {
          _showMessage('Cache size: $_cacheSizeLabel');
        }
      });
    }
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openLanguagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B192B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'App language',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._languages.map((lang) {
                    final langStr = '$lang';
                    final isSelected = _selectedLanguage == langStr;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        langStr,
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing: Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: isSelected
                            ? const Color(0xFF6366F1)
                            : Colors.white38,
                      ),
                      onTap: () {
                        setState(() {
                          _selectedLanguage = langStr;
                        });
                        setModalState(() {});
                        Navigator.pop(ctx);
                        _showMessage('App language set to $_selectedLanguage');
                      },
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openChangeIconPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B192B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Change Icon',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ..._iconStyles.map((style) {
                final styleStr = '$style';
                final active = _selectedIconStyle == styleStr;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.app_shortcut,
                    color: Colors.purpleAccent,
                  ),
                  title: Text(
                    styleStr,
                    style: const TextStyle(color: Colors.white),
                  ),
                  trailing: active
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.chevron_right, color: Colors.white38),
                  onTap: () {
                    setState(() {
                      _selectedIconStyle = styleStr;
                    });
                    Navigator.pop(ctx);
                    _showMessage('App icon switched to $_selectedIconStyle');
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _openBlocklistSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B192B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Blocklist',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_blockedUsers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'No blocked users',
                          style: TextStyle(color: Colors.white60),
                        ),
                      ),
                    )
                  else
                    ...List.generate(_blockedUsers.length, (index) {
                      final userMap = _blockedUsers[index];
                      final userName = '${userMap['name']}';
                      final reason = '${userMap['reason']}';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Colors.white12,
                          child: Icon(Icons.block, color: Colors.redAccent),
                        ),
                        title: Text(
                          userName,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          reason,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                        trailing: TextButton(
                          onPressed: () {
                            setState(() {
                              _blockedUsers.removeAt(index);
                            });
                            setSheetState(() {});
                            _showMessage('$userName unblocked');
                          },
                          child: const Text(
                            'Unblock',
                            style: TextStyle(color: Colors.amber),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openInfoDialog(String title, String bodyText) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B192B),
          title: Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 17),
          ),
          content: Text(
            bodyText,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'OK',
                style: TextStyle(color: Colors.amber),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B192B),
          title: const Text(
            'Delete account',
            style: TextStyle(color: Colors.redAccent, fontSize: 17),
          ),
          content: const Text(
            'Are you sure you want to permanently delete your account data?',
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
                Navigator.pop(ctx);
                _showMessage('Account deletion request submitted');
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  void _cleanCache() {
    setState(() {
      _cacheSizeLabel = '0.00 MB';
    });
    _showMessage('Cache cleaned successfully');
  }

  void _openSwitchAccountsSheet() {
    final accounts = [
      {'name': _store.userName, 'id': 'ID: ${_store.userId}'},
      {'name': 'Guest Account', 'id': 'ID: 90817263'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B192B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Switch Accounts',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...accounts.map((acc) {
                final accName = '${acc['name']}';
                final accId = '${acc['id']}';
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF6366F1),
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(
                    accName,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    accId,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showMessage('Active account: $accName');
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B192B),
          title: const Text(
            'Log out',
            style: TextStyle(color: Colors.white, fontSize: 17),
          ),
          content: const Text(
            'Do you want to log out of your current session?',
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
                Navigator.pop(ctx);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },
              child: const Text(
                'Log out',
                style: TextStyle(color: Colors.amber),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRow({
    required String title,
    String? trailingText,
    bool showArrow = false,
    Widget? trailingWidget,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailingWidget != null)
              trailingWidget
            else ...[
              if (trailingText != null)
                Text(
                  trailingText,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              if (showArrow) ...[
                if (trailingText != null) const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right,
                  color: Colors.white54,
                  size: 20,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      color: Colors.white10,
      height: 1,
      thickness: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        children: [
          _buildRow(
            title: 'App language',
            trailingText: _selectedLanguage,
            showArrow: true,
            onTap: _openLanguagePicker,
          ),
          _buildDivider(),
          _buildRow(
            title: 'Change Icon',
            showArrow: true,
            onTap: _openChangeIconPicker,
          ),
          _buildDivider(),
          _buildRow(
            title: 'Blocklist',
            showArrow: true,
            onTap: _openBlocklistSheet,
          ),
          _buildDivider(),
          _buildRow(
            title: 'Notification Sound',
            trailingWidget: Switch(
              value: _notificationSound,
              activeColor: Colors.white,
              activeTrackColor: const Color(0xFF10B981),
              onChanged: (val) {
                setState(() => _notificationSound = val);
                _showMessage(
                  val
                      ? 'Notification Sound enabled'
                      : 'Notification Sound muted',
                );
              },
            ),
            onTap: () {
              final nextVal = !_notificationSound;
              setState(() => _notificationSound = nextVal);
              _showMessage(
                nextVal
                    ? 'Notification Sound enabled'
                    : 'Notification Sound muted',
              );
            },
          ),
          _buildDivider(),
          _buildRow(
            title: 'Notification Vibration',
            trailingWidget: Switch(
              value: _notificationVibration,
              activeColor: Colors.white,
              activeTrackColor: const Color(0xFF10B981),
              onChanged: (val) {
                setState(() => _notificationVibration = val);
                _showMessage(
                  val
                      ? 'Notification Vibration enabled'
                      : 'Notification Vibration disabled',
                );
              },
            ),
            onTap: () {
              final nextVal = !_notificationVibration;
              setState(() => _notificationVibration = nextVal);
              _showMessage(
                nextVal
                    ? 'Notification Vibration enabled'
                    : 'Notification Vibration disabled',
              );
            },
          ),
          _buildDivider(),
          _buildRow(
            title: 'About Us',
            showArrow: true,
            onTap: () => _openInfoDialog(
              'About Us',
              'Fizz Live Pro brings live streaming, party rooms, private chat, and interactive rooms together in one experience.',
            ),
          ),
          _buildDivider(),
          _buildRow(
            title: 'Delete account',
            showArrow: true,
            onTap: _openDeleteAccountDialog,
          ),
          _buildDivider(),
          _buildRow(
            title: 'Privacy Policy',
            showArrow: true,
            onTap: () => _openInfoDialog(
              'Privacy Policy',
              'We respect your privacy and protect your account activity, chat sessions, and preferences.',
            ),
          ),
          _buildDivider(),
          _buildRow(
            title: 'Clean Cache',
            trailingText: _cacheSizeLabel,
            showArrow: true,
            onTap: _cleanCache,
          ),
          const SizedBox(height: 18),
          Center(
            child: TextButton(
              onPressed: _openSwitchAccountsSheet,
              child: const Text(
                'Switch Accounts',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: _confirmLogout,
              child: const Text(
                'Log out',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
