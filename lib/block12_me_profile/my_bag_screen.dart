import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';

class MyBagScreen extends StatefulWidget {
  const MyBagScreen({super.key});

  @override
  State<MyBagScreen> createState() => _MyBagScreenState();
}

class _MyBagScreenState extends State<MyBagScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;

  final List _bagItems = [
    {'title': 'Royal Gold', 'type': 'Avatar Frame', 'days': '7 Days left'},
    {'title': 'Neon Cyan', 'type': 'Avatar Frame', 'days': '14 Days left'},
    {'title': 'Rose Love', 'type': 'Avatar Frame', 'days': 'Permanent'},
    {'title': 'Purple VIP', 'type': 'Avatar Frame', 'days': '3 Days left'},
  ];

  void _equipFrame(String frameName) {
    _store.setAvatarFrame(frameName);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Equipped frame: $frameName')),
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
          'My Bag',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _bagItems.length,
        itemBuilder: (context, index) {
          final item = _bagItems[index];
          final String title = '${item['title']}';
          final String itemType = '${item['type']}';
          final String daysLeft = '${item['days']}';
          final bool isEquipped = _store.selectedFrameName == title;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1B192B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isEquipped ? Colors.amber : Colors.white10,
              ),
            ),
            child: ListTile(
              leading: const Icon(Icons.backpack, color: Colors.purpleAccent),
              title: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '$itemType • $daysLeft',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isEquipped ? Colors.green : const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _equipFrame(title),
                child: Text(isEquipped ? 'Equipped' : 'Use'),
              ),
            ),
          );
        },
      ),
    );
  }
}
