import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';

class MyGemsAndRechargeScreen extends StatefulWidget {
  final bool focusMonthlyCard;

  const MyGemsAndRechargeScreen({
    super.key,
    this.focusMonthlyCard = false,
  });

  @override
  State<MyGemsAndRechargeScreen> createState() =>
      _MyGemsAndRechargeScreenState();
}

class _MyGemsAndRechargeScreenState extends State<MyGemsAndRechargeScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;

  final List _packs = [
    {'gems': 500, 'price': '₹99'},
    {'gems': 1200, 'price': '₹199'},
    {'gems': 3000, 'price': '₹499'},
    {'gems': 7000, 'price': '₹999'},
  ];

  void _buyGems(int gems, String price) {
    _store.addGems(gems);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Recharged +$gems Gems ($price)')),
    );
  }

  void _buyMonthlyCard() {
    _store.activateMonthlyCard(bonusGems: 500);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Monthly Card activated! +500 Gems added')),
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
          'My Gems & Recharge',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4C3AE3), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Available Gems',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_store.gemsBalance}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.diamond, color: Colors.amber, size: 34),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: widget.focusMonthlyCard
                  ? const Color(0xFF33294A)
                  : const Color(0xFF1D1B36),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: widget.focusMonthlyCard
                    ? Colors.amber
                    : Colors.white12,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.workspace_premium, color: Colors.amber, size: 28),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Spend Less, Get More Gems!',
                        style: TextStyle(
                          color: Colors.amber,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Monthly Card • +500 instant bonus Gems',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: _buyMonthlyCard,
                  child: Text(_store.hasMonthlyCard ? 'Renew' : 'Get'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Recharge Packs',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ..._packs.map((pack) {
            final int gems = int.tryParse('${pack['gems']}') ?? 0;
            final String price = '${pack['price']}';
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1B192B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const Icon(Icons.diamond, color: Colors.cyanAccent),
                title: Text(
                  '$gems Gems',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF97316),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _buyGems(gems, price),
                  child: Text(price),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
