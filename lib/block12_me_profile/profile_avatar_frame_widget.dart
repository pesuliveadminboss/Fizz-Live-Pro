import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';

class ProfileAvatarFrameScreen extends StatefulWidget {
  const ProfileAvatarFrameScreen({super.key});

  @override
  State<ProfileAvatarFrameScreen> createState() =>
      _ProfileAvatarFrameScreenState();
}

class _ProfileAvatarFrameScreenState extends State<ProfileAvatarFrameScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;

  final List _frames = [
    {
      'name': 'Royal Gold',
      'badge': 'VIP Frame',
      'color': const Color(0xFFF59E0B),
    },
    {
      'name': 'Neon Cyan',
      'badge': 'Live Glow',
      'color': const Color(0xFF06B6D4),
    },
    {
      'name': 'Rose Love',
      'badge': 'Couple / Gift',
      'color': const Color(0xFFEC4899),
    },
    {
      'name': 'Purple VIP',
      'badge': 'Party Elite',
      'color': const Color(0xFF8B5CF6),
    },
  ];

  void _selectFrame(String frameName) {
    _store.setAvatarFrame(frameName);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Avatar frame updated: $frameName')),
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
          'Avatar & Frame',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 18),
          Center(
            child: ProfileAvatarWithFrame(
              size: 96,
              frameName: _store.selectedFrameName,
              initials: _store.userName.isNotEmpty ? _store.userName[0] : 'C',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Active Frame: ${_store.selectedFrameName}',
            style: const TextStyle(
              color: Colors.amber,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _frames.length,
              itemBuilder: (context, index) {
                final item = _frames[index];
                final String name = '${item['name']}';
                final String badge = '${item['badge']}';
                final Color color = item['color'] is Color
                    ? item['color'] as Color
                    : const Color(0xFFF59E0B);
                final bool isSelected = _store.selectedFrameName == name;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B192B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? color : Colors.white12,
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: color.withOpacity(0.22),
                      child: Icon(Icons.auto_awesome, color: color),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      badge,
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isSelected ? Colors.green : const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _selectFrame(name),
                      child: Text(isSelected ? 'Applied' : 'Apply'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileAvatarWithFrame extends StatelessWidget {
  final double size;
  final String frameName;
  final String initials;

  const ProfileAvatarWithFrame({
    super.key,
    required this.size,
    required this.frameName,
    required this.initials,
  });

  Color _resolveFrameColor() {
    switch (frameName) {
      case 'Neon Cyan':
        return const Color(0xFF06B6D4);
      case 'Rose Love':
        return const Color(0xFFEC4899);
      case 'Purple VIP':
        return const Color(0xFF8B5CF6);
      case 'Royal Gold':
      default:
        return const Color(0xFFF59E0B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = _resolveFrameColor();
    return Container(
      width: size + 10,
      height: size + 10,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(0.45),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: const Color(0xFF28244A),
        child: Text(
          initials.toUpperCase(),
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.34,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
