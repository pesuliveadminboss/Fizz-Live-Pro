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
  final TextEditingController _feedbackController = TextEditingController();
  bool _notificationsEnabled = true;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1D1B36),
          title: const Text(
            'Log Out',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to log out of your account?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white54),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                _store.logout();
                Navigator.pop(dialogContext);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out successfully!')),
                );
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );
  }

  void _submitFeedback() {
    final msg = _feedbackController.text.trim();
    if (msg.isEmpty) return;
    _feedbackController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Feedback sent! Thank you.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121026),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Settings & Support',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            value: _notificationsEnabled,
            activeColor: const Color(0xFFF97316),
            tileColor: const Color(0xFF1B192B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text(
              'Push Notifications',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
            subtitle: const Text(
              'Receive chat & live alerts',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            onChanged: (val) => setState(() => _notificationsEnabled = val),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1B192B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Feedback',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _feedbackController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Write your feedback...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF121026),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _submitFeedback,
                    child: const Text('Send Feedback'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1B192B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const ListTile(
              leading: Icon(Icons.arrow_circle_up, color: Colors.amber),
              title: Text(
                'App Update',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              subtitle: Text(
                'You are on the latest build (v1.0.0)',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _store.isLoggedIn
                  ? Colors.redAccent
                  : const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _store.isLoggedIn
                ? _confirmLogout
                : () {
                    _store.loginAgain();
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Logged back in!')),
                    );
                  },
            icon: Icon(_store.isLoggedIn ? Icons.logout : Icons.login),
            label: Text(_store.isLoggedIn ? 'Log Out' : 'Log In Again'),
          ),
        ],
      ),
    );
  }
}
