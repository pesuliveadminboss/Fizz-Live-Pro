import 'package:flutter/material.dart';

class MeProfileActionGrid extends StatelessWidget {
  final void Function(String actionTitle) onSelectAction;

  const MeProfileActionGrid({
    super.key,
    required this.onSelectAction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () => onSelectAction('Monthly Card'),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2438),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.withOpacity(0.35)),
            ),
            child: const Row(
              children: [
                Icon(Icons.workspace_premium, color: Colors.amber),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Spend Less, Get More Gems!',
                        style: TextStyle(
                          color: Colors.amber,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Update to Monthly Card',
                        style: TextStyle(color: Colors.white60, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white54),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1B192B),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildShortcutItem(
                    'SVIP',
                    Icons.verified_user,
                    Colors.amber,
                  ),
                  _buildShortcutItem(
                    'My Bag',
                    Icons.backpack,
                    Colors.purpleAccent,
                  ),
                  _buildShortcutItem(
                    'Gems Center',
                    Icons.diamond,
                    Colors.orangeAccent,
                  ),
                  _buildShortcutItem(
                    'Payment details',
                    Icons.credit_card,
                    Colors.lightBlueAccent,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildShortcutItem(
                    'My Level',
                    Icons.military_tech,
                    Colors.amberAccent,
                  ),
                  _buildShortcutItem(
                    'Sign-in',
                    Icons.event_available,
                    Colors.orange,
                  ),
                  _buildShortcutItem(
                    'Reward',
                    Icons.card_giftcard,
                    Colors.tealAccent,
                  ),
                  const SizedBox(width: 68),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1B192B),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              _buildMenuTile('Settings', Icons.settings, Colors.cyanAccent),
              const Divider(color: Colors.white10, height: 1),
              _buildMenuTile('Feedback', Icons.mail_outline, Colors.blueAccent),
              const Divider(color: Colors.white10, height: 1),
              _buildMenuTile('Update', Icons.arrow_circle_up, Colors.amber),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShortcutItem(String label, IconData icon, Color color) {
    return InkWell(
      onTap: () => onSelectAction(label),
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(String title, IconData icon, Color color) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white38),
      onTap: () => onSelectAction(title),
    );
  }
}
