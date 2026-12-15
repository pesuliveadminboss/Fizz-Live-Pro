import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';
import 'settings_hub_store.dart';

class UserStreamerProfileDetailScreen extends StatefulWidget {
  const UserStreamerProfileDetailScreen({super.key});

  @override
  State<UserStreamerProfileDetailScreen> createState() =>
      _UserStreamerProfileDetailScreenState();
}

class _UserStreamerProfileDetailScreenState
    extends State<UserStreamerProfileDetailScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;
  final SettingsHubStore _hub = SettingsHubStore.instance;
  late final TextEditingController _nameController;
  late final TextEditingController _regionController;
  bool _isStreamerMode = false;

  @override
  void initState() {
    super.initState();
    final initialName = _hub.activeUserName.trim().isNotEmpty
        ? _hub.activeUserName
        : _store.userName;
    final initialRegion = _hub.activeCountry.trim().isNotEmpty
        ? _hub.activeCountry
        : _store.regionText;
    _isStreamerMode = _hub.activeGender.toLowerCase() == 'female';
    _nameController = TextEditingController(text: initialName);
    _regionController = TextEditingController(text: initialRegion);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final cleanName = _nameController.text.trim().isEmpty
        ? (_hub.activeUserName.trim().isNotEmpty
            ? _hub.activeUserName
            : _store.userName)
        : _nameController.text.trim();
    final cleanCountry = _regionController.text.trim().isEmpty
        ? (_hub.activeCountry.trim().isNotEmpty
            ? _hub.activeCountry
            : _store.regionText)
        : _regionController.text.trim();
    final updatedGender = _isStreamerMode ? 'Female' : 'Male';

    _store.updateProfileInfo(
      name: cleanName,
      region: cleanCountry,
    );
    _hub.updateActiveProfileDetails(
      name: cleanName,
      gender: updatedGender,
      country: cleanCountry,
    );
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile details updated!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeId = _hub.activeUserId.trim().isNotEmpty
        ? _hub.activeUserId
        : _store.userId;
    final genderSymbol = _hub.activeGenderSymbol;
    final ageValue = _hub.activeAge;
    final countryValue = _hub.activeCountry.trim().isNotEmpty
        ? _hub.activeCountry
        : _store.regionText;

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
                  _isStreamerMode
                      ? 'Streamer ID: $activeId'
                      : 'User ID: $activeId',
                  style: const TextStyle(color: Colors.amber, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  '$genderSymbol $ageValue yrs • $countryValue • Level: Lv.${_store.level} • Frame: ${_store.selectedFrameName}',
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
