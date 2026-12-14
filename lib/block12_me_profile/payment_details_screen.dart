import 'package:flutter/material.dart';

class PaymentDetailsScreen extends StatelessWidget {
  const PaymentDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = [
      {
        'title': '1200 Gems Recharge',
        'date': 'Today • UPI',
        'amount': '₹199',
        'status': 'Completed',
      },
      {
        'title': '500 Gems Recharge',
        'date': 'Yesterday • Wallet',
        'amount': '₹99',
        'status': 'Completed',
      },
      {
        'title': 'Monthly Card Bonus',
        'date': '3 days ago • Promo',
        'amount': '+500 Gems',
        'status': 'Credited',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121026),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Payment Details',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: history.length,
        itemBuilder: (context, index) {
          final item = history[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1B192B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(Icons.receipt_long, color: Colors.lightBlueAccent),
              title: Text(
                item['title']!,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${item['date']} • ${item['status']}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              trailing: Text(
                item['amount']!,
                style: const TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
