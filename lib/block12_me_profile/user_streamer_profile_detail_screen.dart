import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';

class UserStreamerProfileDetailScreen extends StatefulWidget {
  const UserStreamerProfileDetailScreen({super.key});

  @override
  State<UserStreamerProfileDetailScreen> createState() =>
      _UserStreamerProfileDetailScreenState();
}

class _UserStreamerProfileDetailScreenState
    extends State<UserStreamerProfileDetailScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;
  late final TextEditingController _nameController;
  late final TextEditingController _regionController;
  bool _isStreamerMode = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _store.userName);
    _regionController = TextEditingController(text: _store.regionText);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    _store.updateProfileInfo(
      name: _nameController.text,
      region: _regionController.text,
    );
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile details updated!')),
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
          'Profile Details',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            value: _isStreamerMode,
            activeColor: const Color(0xFFF97316),
            tileColor: const Color(0xFF1D1B36),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text(
              'Streamer Profile View',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
            subtitle: Text(
              _isStreamerMode
                  ? 'Showing Streamer Host Details'
                  : 'Showing User Account Details',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
            onChanged: (val) => setState(() => _isStreamerMode = val),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1B36),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isStreamerMode ? 'Streamer ID: ${_store.userId}' : 'User ID: ${_store.userId}',
                  style: const TextStyle(color: Colors.amber, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  'Level: Lv.${_store.level} • Frame: ${_store.selectedFrameName}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Display Name',
              labelStyle: const TextStyle(color: Colors.white60),
              filled: true,
              fillColor: const Color(0xFF1D1B36),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _regionController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Region / Location',
              labelStyle: const TextStyle(color: Colors.white60),
              filled: true,
              fillColor: const Color(0xFF1D1B36),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _saveProfile,
            child: const Text('Save Profile'),
          ),
        ],
      ),
    );
  }
}
