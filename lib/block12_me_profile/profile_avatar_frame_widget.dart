import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'me_profile_state_store.dart';

class ProfileAvatarFrameScreen extends StatefulWidget {
  const ProfileAvatarFrameScreen({super.key});

  @override
  State<ProfileAvatarFrameScreen> createState() =>
      _ProfileAvatarFrameScreenState();
}

class _ProfileAvatarFrameScreenState extends State<ProfileAvatarFrameScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;
  final ImagePicker _picker = ImagePicker();

  final List> _frames = [
    {'name': 'None', 'color': Colors.transparent},
    {'name': 'Royal Gold', 'color': Colors.amber},
    {'name': 'Neon Cyan', 'color': Colors.cyanAccent},
    {'name': 'Rose Love', 'color': Colors.pinkAccent},
    {'name': 'Purple VIP', 'color': Colors.purpleAccent},
  ];

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (!mounted || file == null) return;

      final label = file.name.isNotEmpty
          ? file.name
          : (source == ImageSource.camera ? 'camera_avatar.jpg' : 'gallery_avatar.jpg');

      _store.setAvatarPhoto(label);
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile photo updated: $label')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick photo: $e')),
      );
    }
  }

  Color _currentFrameColor() {
    for (final item in _frames) {
      if (item['name'] == _store.selectedFrameName) {
        return item['color'] as Color;
      }
    }
    return Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    final frameColor = _currentFrameColor();

    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121026),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Avatar & Frame',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: frameColor == Colors.transparent
                      ? Colors.white24
                      : frameColor,
                  width: frameColor == Colors.transparent ? 2 : 4,
                ),
              ),
              child: CircleAvatar(
                radius: 46,
                backgroundColor: const Color(0xFF2D2759),
                child: Text(
                  _store.userName.isNotEmpty
                      ? _store.userName[0].toUpperCase()
                      : 'M',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              _store.customPhotoLabel.isNotEmpty
                  ? 'Photo: ${_store.customPhotoLabel}'
                  : 'Default Avatar • Frame: ${_store.selectedFrameName}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF97316),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camera'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Choose Avatar Frame',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _frames.map((item) {
              final String name = item['name'] as String;
              final Color color = item['color'] as Color;
              final bool selected = _store.selectedFrameName == name;

              return ChoiceChip(
                selected: selected,
                selectedColor: const Color(0xFF6366F1),
                backgroundColor: const Color(0xFF1D1B36),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color == Colors.transparent
                            ? Colors.white38
                            : color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      name,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                onSelected: (_) {
                  _store.setAvatarFrame(name);
                  setState(() {});
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
