import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'settings_hub_store.dart';
import 'privacy_policy_screen.dart';
import 'admin_access_guard.dart';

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
  final SettingsHubStore _hub = SettingsHubStore.instance;
  final AdminAccessGuard _adminGuard = AdminAccessGuard.instance;

  @override
  void initState() {
    super.initState();
    _hub.stateRevision.addListener(_onHubChanged);
    _adminGuard.adminModeNotifier.addListener(_onHubChanged);
    if (widget.initialSectionIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.initialSectionIndex == 1) {
          _openBlocklistSheet();
        } else if (widget.initialSectionIndex == 2) {
          _openCleanCacheDialog();
        }
      });
    }
  }

  @override
  void dispose() {
    _hub.stateRevision.removeListener(_onHubChanged);
    _adminGuard.adminModeNotifier.removeListener(_onHubChanged);
    super.dispose();
  }

  void _onHubChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    _hub.triggerAlertFeedback(playSound: true, vibrate: true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openAdminEmailGateDialog() {
    if (_adminGuard.isAdminUnlocked) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AdminControlPanelScreen()),
      );
      return;
    }

    final emailCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B192B),
          title: const Text(
            'Admin Email Login',
            style: TextStyle(color: Colors.amber, fontSize: 17),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter your registered Admin Email to unlock Admin Full Control. Other emails stay in normal User/Streamer mode.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Enter email address',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: const Color(0xFF121026),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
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
                final inputEmail = emailCtrl.text.trim();
                final matched = _adminGuard.evaluateLoginEmail(inputEmail);
                Navigator.pop(ctx);
                if (matched) {
                  _showSnack('Admin verified — Full Control unlocked');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminControlPanelScreen(),
                    ),
                  );
                } else {
                  _showSnack('Standard email — User / Streamer mode');
                }
              },
              child: const Text(
                'Continue',
                style: TextStyle(color: Colors.amber),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openLanguagePicker() {
    String query = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1B192B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtered = [];
            for (var i = 0; i < _hub.appLanguages.length; i++) {
              final item = '${_hub.appLanguages[i]}';
              if (query.isEmpty ||
                  item.toLowerCase().contains(query.toLowerCase())) {
                filtered.add(item);
              }
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(ctx).size.height * 0.68,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _hub.tr('app_language'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              _hub.setLanguage('English');
                              Navigator.pop(ctx);
                              _showSnack('Default language set to English');
                            },
                            child: const Text(
                              'Reset English',
                              style: TextStyle(color: Colors.amber),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText:
                              'Search language (Tamil, Hindi, Chinese, Urdu...)',
                          hintStyle: const TextStyle(color: Colors.white54),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.white54,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF121026),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (val) {
                          setSheetState(() {
                            query = val.trim();
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final langName = '${filtered[index]}';
                            final isSelected =
                                _hub.selectedLanguage.value == langName;
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                langName,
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
                                _hub.setLanguage(langName);
                                Navigator.pop(ctx);
                                _showSnack('Language changed to $langName');
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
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
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _hub.tr('change_icon'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...List.generate(_hub.iconStyles.length, (index) {
                  final styleMap = _hub.iconStyles[index];
                  final name = '${styleMap['name']}';
                  final subtitle = '${styleMap['subtitle']}';
                  final int colorVal =
                      int.tryParse('${styleMap['colorValue']}') ?? 0xFF8B5CF6;
                  final accent = Color(colorVal);
                  final isSelected = _hub.selectedIconStyle.value == name;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: accent, width: 1.5),
                      ),
                      child: Icon(Icons.apps, color: accent),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      subtitle,
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    trailing: Icon(
                      isSelected ? Icons.check_circle : Icons.chevron_right,
                      color: isSelected ? Colors.green : Colors.white38,
                    ),
                    onTap: () {
                      _hub.setIconStyle(name);
                      Navigator.pop(ctx);
                      _showSnack('Icon updated to $name');
                    },
                  );
                }),
              ],
            ),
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
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_hub.tr('blocklist')} (${_hub.blockedUsers.length})',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_hub.blockedUsers.isEmpty)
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
                      ...List.generate(_hub.blockedUsers.length, (index) {
                        final entry = _hub.blockedUsers[index];
                        final name = '${entry['name']}';
                        final reason = '${entry['reason']}';
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            backgroundColor: Colors.white12,
                            child: Icon(Icons.block, color: Colors.redAccent),
                          ),
                          title: Text(
                            name,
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
                              _hub.unblockUserAt(index);
                              setSheetState(() {});
                              _showSnack('$name unblocked');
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
              ),
            );
          },
        );
      },
    );
  }

  void _openCleanCacheDialog() {
    final idController = TextEditingController(text: _hub.activeUserId);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B192B),
          title: Text(
            _hub.tr('clean_cache'),
            style: const TextStyle(color: Colors.white, fontSize: 17),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Clears cache for a fresh start. Enter your User ID anytime to restore your saved likes, favorites & profile data:',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: idController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'User ID for Restore',
                  labelStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: const Color(0xFF121026),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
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
                final restoreId = idController.text.trim();
                _hub.cleanCacheKeepVault();
                if (restoreId.isNotEmpty) {
                  _hub.restoreAccountFromVaultById(restoreId);
                }
                Navigator.pop(ctx);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              },
              child: const Text(
                'Clean & Restart',
                style: TextStyle(color: Colors.amber),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openSwitchAccountsSheet() {
    final nameCtrl = TextEditingController();
    final idCtrl = TextEditingController();
    String selectedMethod = 'Phone';
    String selectedGender = 'Male';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1B192B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _hub.tr('switch_accounts'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Active: ${_hub.activeUserName} (${_hub.activeUserId}) • Likes: ${_hub.activeLikedIds.length} • Favs: ${_hub.activeFavoriteIds.length}',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(_hub.savedAccounts.length, (index) {
                        final acc = _hub.savedAccounts[index];
                        final accId = '${acc['userId']}';
                         final accName = '${acc['name']}';
                        final accMethod = '${acc['method']}';
                        final likesList = acc['likedIds'] is List
                            ? List.from(acc['likedIds'])
                            : [];
                        final favsList = acc['favoriteIds'] is List
                            ? List.from(acc['favoriteIds'])
                            : [];
                        final isCurrent = _hub.activeUserId == accId;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF121026),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isCurrent ? Colors.amber : Colors.white12,
                            ),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isCurrent
                                  ? Colors.amber
                                  : const Color(0xFF6366F1),
                              child: Icon(
                                Icons.person,
                                color: isCurrent ? Colors.black : Colors.white,
                              ),
                            ),
                            title: Text(
                              accName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '$accMethod • ID: $accId\nLikes: ${likesList.length} • Favorites ♥: ${favsList.length}',
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 11,
                              ),
                            ),
                            trailing: Text(
                              isCurrent ? 'Active' : 'Switch',
                              style: TextStyle(
                                color:
                                    isCurrent ? Colors.greenAccent : Colors.amber,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onTap: () {
                              _hub.switchToAccountById(accId);
                              setSheetState(() {});
                              Navigator.pop(ctx);
                              _showSnack('Switched to $accName ($accId)');
                            },
                          ),
                        );
                      }),
                      const Divider(color: Colors.white12),
                      const Text(
                        'Add / Login Another Account on this Device',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedMethod,
                        dropdownColor: const Color(0xFF121026),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Login Type',
                          labelStyle: const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: const Color(0xFF121026),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'Phone', child: Text('Phone Number')),
                          DropdownMenuItem(
                              value: 'Email', child: Text('Email ID')),
                          DropdownMenuItem(
                              value: 'Google', child: Text('Google')),
                          DropdownMenuItem(
                              value: 'Fast Login', child: Text('Fast Login')),
                          DropdownMenuItem(
                              value: 'Guest', child: Text('Guest')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() => selectedMethod = val);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: nameCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Account Name (e.g., Arun / Guest)',
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: const Color(0xFF121026),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: idCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Account ID / Phone / Email',
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: const Color(0xFF121026),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Text(
                            'Gender: ',
                            style: TextStyle(color: Colors.white70),
                          ),
                          ChoiceChip(
                            label: const Text('Male'),
                            selected: selectedGender == 'Male',
                            onSelected: (_) =>
                                setSheetState(() => selectedGender = 'Male'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Female'),
                            selected: selectedGender == 'Female',
                            onSelected: (_) =>
                                setSheetState(() => selectedGender = 'Female'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6366F1),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            final newName = nameCtrl.text.trim().isEmpty
                                ? '$selectedMethod User'
                                : nameCtrl.text.trim();
                            final newId = idCtrl.text.trim().isEmpty
                                ? '${selectedMethod.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch % 10000}'
                                : idCtrl.text.trim();
                            final isAdmin =
                                _adminGuard.evaluateLoginEmail(newId);
                            if (!isAdmin) {
                              _hub.registerOrLoginAccount(
                                userId: newId,
                                name: newName,
                                method: selectedMethod,
                                gender: selectedGender,
                              );
                            }
                            Navigator.pop(ctx);
                            if (isAdmin) {
                              _showSnack('Admin Email detected — Full Control');
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const AdminControlPanelScreen(),
                                ),
                              );
                            } else {
                              _showSnack('Logged in & synced $newName');
                            }
                          },
                          child: const Text('Save & Switch to Account'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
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
          title: Text(
            _hub.tr('delete_account'),
            style: const TextStyle(color: Colors.redAccent, fontSize: 17),
          ),
          content: const Text(
            'This will permanently delete your active account data on this app. Next time it will start fresh from the initial onboarding / Male or Female screen.',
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
                _adminGuard.lockAdminMode();
                _hub.deleteCurrentAccountCompletely();
                Navigator.pop(ctx);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },
              child: const Text(
                'Delete Account',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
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

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B192B),
          title: Text(
            _hub.tr('log_out'),
            style: const TextStyle(color: Colors.white, fontSize: 17),
          ),
          content: const Text(
            'Log out of the current session and return to the initial screen?',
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
                _adminGuard.lockAdminMode();
                _hub.logoutSession();
                Navigator.pop(ctx);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
                SystemNavigator.pop();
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
                Flexible(
                  child: Text(
                    trailingText,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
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
    final soundOn = _hub.notificationSoundEnabled.value;
    final vibOn = _hub.notificationVibrationEnabled.value;
    final adminUnlocked = _adminGuard.isAdminUnlocked;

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
        title: Text(
          _hub.tr('settings'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        children: [
          _buildRow(
            title: _hub.tr('app_language'),
            trailingText: _hub.selectedLanguage.value,
            showArrow: true,
            onTap: _openLanguagePicker,
          ),
          _buildDivider(),
          _buildRow(
            title: _hub.tr('change_icon'),
            trailingText: _hub.selectedIconStyle.value,
            showArrow: true,
            onTap: _openChangeIconPicker,
          ),
          _buildDivider(),
          _buildRow(
            title: _hub.tr('blocklist'),
            trailingText: '${_hub.blockedUsers.length}',
            showArrow: true,
            onTap: _openBlocklistSheet,
          ),
          _buildDivider(),
          _buildRow(
            title: _hub.tr('notification_sound'),
            trailingWidget: Switch(
              value: soundOn,
              activeColor: Colors.white,
              activeTrackColor: const Color(0xFF10B981),
              onChanged: (val) {
                _hub.setNotificationSound(val);
                _showSnack(
                  val
                      ? 'Notification Sound ON'
                      : 'Notification Sound OFF',
                );
              },
            ),
            onTap: () {
              final nextVal = !soundOn;
              _hub.setNotificationSound(nextVal);
              _showSnack(
                nextVal
                    ? 'Notification Sound ON'
                    : 'Notification Sound OFF',
              );
            },
          ),
          _buildDivider(),
          _buildRow(
            title: _hub.tr('notification_vibration'),
            trailingWidget: Switch(
              value: vibOn,
              activeColor: Colors.white,
              activeTrackColor: const Color(0xFF10B981),
              onChanged: (val) {
                _hub.setNotificationVibration(val);
                _showSnack(
                  val
                      ? 'Notification Vibration ON'
                      : 'Notification Vibration OFF',
                );
              },
            ),
            onTap: () {
              final nextVal = !vibOn;
              _hub.setNotificationVibration(nextVal);
              _showSnack(
                nextVal
                    ? 'Notification Vibration ON'
                    : 'Notification Vibration OFF',
              );
            },
          ),
          _buildDivider(),
          _buildRow(
            title: _hub.tr('about_us'),
            showArrow: true,
            onTap: () => _openInfoDialog(
              _hub.tr('about_us'),
              'Fizz Live Pro live streaming, party room, match, and private chat platform.',
            ),
          ),
          _buildDivider(),
          _buildRow(
            title: _hub.tr('delete_account'),
            showArrow: true,
            onTap: _openDeleteAccountDialog,
          ),
          _buildDivider(),
          _buildRow(
            title: _hub.tr('privacy_policy'),
            showArrow: true,
            onTap: () {
              _hub.triggerAlertFeedback(playSound: true, vibrate: false);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacyPolicyScreen(
                    contactEmail: 'fizzliveproadmin@gmail.com',
                  ),
                ),
              );
            },
          ),
          _buildDivider(),
          _buildRow(
            title: _hub.tr('clean_cache'),
            trailingText: _hub.cacheSizeLabel.value,
            showArrow: true,
            onTap: _openCleanCacheDialog,
          ),
          _buildDivider(),
          _buildRow(
            title: 'Admin Email Gate',
            trailingText: adminUnlocked ? 'Unlocked' : 'Verify',
            showArrow: true,
            onTap: _openAdminEmailGateDialog,
          ),
          const SizedBox(height: 18),
          Center(
            child: TextButton(
              onPressed: _openSwitchAccountsSheet,
              child: Text(
                _hub.tr('switch_accounts'),
                style: const TextStyle(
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
              child: Text(
                _hub.tr('log_out'),
                style: const TextStyle(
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
          
           
