import 'package:flutter/material.dart';
import 'me_profile_state_store.dart';

class BeansCenterIncomeScreen extends StatefulWidget {
  const BeansCenterIncomeScreen({super.key});

  @override
  State<BeansCenterIncomeScreen> createState() =>
      _BeansCenterIncomeScreenState();
}

class _BeansCenterIncomeScreenState extends State<BeansCenterIncomeScreen> {
  final MeProfileStateStore _store = MeProfileStateStore.instance;

  void _convertIncome(int beansAmount) {
    _store.convertIncomeToBeans(beansAmount);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Converted income: +$beansAmount Beans')),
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
          'Beans Center',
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
                colors: [Color(0xFF2563EB), Color(0xFF38BDF8)],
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
                      'Total Beans Balance',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_store.beansBalance}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.monetization_on,
                  color: Colors.amber,
                  size: 34,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Convert Income to Beans',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          _buildConvertTile(250, 'Live & Chat Earnings'),
          const SizedBox(height: 10),
          _buildConvertTile(1000, 'Host Bonus Pool'),
          const SizedBox(height: 10),
          _buildConvertTile(2500, 'Monthly Creator Income'),
        ],
      ),
    );
  }

  Widget _buildConvertTile(int beans, String sourceLabel) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1B192B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const Icon(Icons.savings, color: Colors.amber),
        title: Text(
          '+$beans Beans',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          sourceLabel,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
          ),
          onPressed: () => _convertIncome(beans),
          child: const Text('Convert'),
        ),
      ),
    );
  }
}
