import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_hub_store.dart';
import 'admin_access_guard.dart';
import '../block1_auth_onboarding/login_auth_screen.dart';

class SettingsAccountActions {
  SettingsAccountActions._();

  static final SettingsAccountActions instance = SettingsAccountActions._();

  final SettingsHubStore _hub = SettingsHubStore.instance;
  final AdminAccessGuard _adminGuard = AdminAccessGuard.instance;

  void openSwitchAccountsSheet(
    BuildContext context, {
    required void Function(String message) onNotify,
  }) {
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
                                color: isCurrent
                                    ? Colors.greenAccent
                                    : Colors.amber,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onTap: () {
                              _hub.switchToAccountById(accId);
                              setSheetState(() {});
                              Navigator.pop(ctx);
                              onNotify('Switched to $accName ($accId)');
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
                            final rawInput = idCtrl.text.trim();
                            final isAdmin =
                                _adminGuard.evaluateLoginEmail(rawInput);
                            if (!isAdmin) {
                              _hub.registerOrLoginAccount(
                                userId: rawInput.isEmpty
                                    ? _hub.allocateNextSixDigitId()
                                    : rawInput,
                                name: newName,
                                method: selectedMethod,
                                gender: selectedGender,
                              );
                            }
                            Navigator.pop(ctx);
                            if (isAdmin) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const AdminControlPanelScreen(),
                                ),
                              );
                            } else {
                              onNotify('Logged in & synced $newName');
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

  void openDeleteAccountDialog(BuildContext context) {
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
              onPressed: () async {
                final removedId = _hub.activeUserId;
                _adminGuard.lockAdminMode();
                _hub.deleteCurrentAccountCompletely();
                if (removedId.isNotEmpty) {
                  GlobalAuthRegistry.registeredIdentifiers.remove(removedId);
                }
                try {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('is_profile_completed', false);
                } catch (_) {}
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!context.mounted) return;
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
}
