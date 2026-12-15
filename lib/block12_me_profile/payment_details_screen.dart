import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'me_profile_state_store.dart';
import 'settings_hub_store.dart';

class PaymentDetailsScreen extends StatefulWidget {
  final void Function(Map complaintPayload)? onComplaintSubmitted;

  const PaymentDetailsScreen({
    super.key,
    this.onComplaintSubmitted,
  });

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  final MeProfileStateStore _profileStore = MeProfileStateStore.instance;
  final SettingsHubStore _hub = SettingsHubStore.instance;

  List _buildRechargeRecords() {
    final records = [
      {
        'dateRange': '2026-11-15 - 2026-12-15',
        'title': 'Recharge',
        'coins': 8100,
        'amount': '₹200.00',
        'orderNumber': '1796303586878915026iyvHoO',
        'paymentOrderId': '20261203131307004591383',
        'dateLabel': '2026-12-03',
        'orderTime': '2026-12-03 18:43:06',
        'paymentTime': '2026-12-03 18:43:16',
        'paymentMethod': 'Web Pay',
        'status': 'Success',
      },
    ];

    try {
      final rawTxns = _profileStore.transactions;
      for (var i = 0; i < rawTxns.length; i++) {
        final item = rawTxns[i];
        if (item is Map) {
          final kindText = '${item['type'] ?? item['title'] ?? 'Recharge'}';
          final lowerKind = kindText.toLowerCase();
          if (lowerKind.contains('recharge') ||
              lowerKind.contains('gem') ||
              lowerKind.contains('coin') ||
              lowerKind.contains('diamond') ||
              lowerKind.contains('pack') ||
              lowerKind.contains('top')) {
            final statusRaw = '${item['status'] ?? 'Success'}';
            final isFail = statusRaw.toLowerCase().contains('fail');
            final coinsVal = item['coins'] ?? item['gems'] ?? 0;
            final amtRaw = item['amount'] ?? '₹200.00';
            final amtStr = '$amtRaw'.startsWith('₹') ? '$amtRaw' : '₹$amtRaw';
            final timeStr = '${item['time'] ?? '2026-12-03 18:43:06'}';
            final datePart =
                timeStr.length >= 10 ? timeStr.substring(0, 10) : '2026-12-03';
            final ordNum =
                '${item['orderNumber'] ?? '1796303586878915026iyvHo${i + 1}'}';
            final payOrdId =
                '${item['paymentOrderId'] ?? '2026120313130700459138${i + 4}'}';

            records.add({
              'dateRange': '2026-11-15 - 2026-12-15',
              'title': 'Recharge',
              'coins': coinsVal,
              'amount': amtStr,
              'orderNumber': ordNum,
              'paymentOrderId': payOrdId,
              'dateLabel': datePart,
              'orderTime': timeStr,
              'paymentTime': timeStr,
              'paymentMethod': '${item['method'] ?? 'Web Pay'}',
              'status': isFail ? 'Failed' : 'Success',
            });
          }
        }
      }
    } catch (_) {}

    return records;
  }

  void _openContactUsPage(Map record) {
    _hub.triggerAlertFeedback(playSound: true, vibrate: false);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _RechargeContactUsScreen(
          record: record,
          onSubmitted: widget.onComplaintSubmitted,
        ),
      ),
    );
  }

  void _openReceiptDetailPage(Map record) {
    _hub.triggerAlertFeedback(playSound: true, vibrate: false);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _RechargeReceiptDetailScreen(
          record: record,
          onContactUs: () => _openContactUsPage(record),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final records = _buildRechargeRecords();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 28, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              itemCount: records.length,
              separatorBuilder: (_, __) => const Divider(
                height: 20,
                thickness: 0.7,
                color: Color(0xFFE5E7EB),
              ),
              itemBuilder: (context, index) {
                final rec = records[index] as Map;
                final dateRange = '${rec['dateRange']}';
                final title = '${rec['title']}';
                final coins = '${rec['coins']}';
                final amount = '${rec['amount']}';
                final orderNum = '${rec['orderNumber']}';
                final dateLabel = '${rec['dateLabel']}';
                final status = '${rec['status']}';
                final isSuccess = status.toLowerCase() == 'success';

                return InkWell(
                  onTap: () => _openReceiptDetailPage(rec),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            dateRange,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.favorite,
                                size: 14,
                                color: Color(0xFFFF7A90),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '+$coins',
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            amount,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Order num:',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              orderNum,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dateLabel,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            status,
                            style: TextStyle(
                              color: isSuccess
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFDC2626),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14, top: 6),
              child: GestureDetector(
                onTap: () => _openContactUsPage(records.first as Map),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Have problems? Contact us',
                      style: TextStyle(
                        color: Color(0xFF2563EB),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Color(0xFF2563EB),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RechargeReceiptDetailScreen extends StatelessWidget {
  final Map record;
  final VoidCallback onContactUs;

  const _RechargeReceiptDetailScreen({
    required this.record,
    required this.onContactUs,
  });

  void _copyValue(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    SettingsHubStore.instance.triggerAlertFeedback(playSound: true, vibrate: false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $label'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final amount = '${record['amount']}';
    final status = '${record['status']}';
    final coins = '${record['coins']}';
    final method = '${record['paymentMethod']}';
    final paymentOrderId = '${record['paymentOrderId']}';
    final orderNumber = '${record['orderNumber']}';
    final orderTime = '${record['orderTime']}';
    final paymentTime = '${record['paymentTime']}';
    final isSuccess = status.toLowerCase() == 'success';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00B96B),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 28, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: isSuccess
                ? const Color(0xFF00B96B)
                : const Color(0xFFDC2626),
            padding: const EdgeInsets.only(top: 16, bottom: 28),
            child: Column(
              children: [
                Text(
                  amount,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isSuccess ? 'Successfully' : 'Failed',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Product:',
                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.favorite,
                            size: 14,
                            color: Color(0xFFFF7A90),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            coins,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Payment method:',
                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.receipt_long,
                            size: 15,
                            color: Colors.black54,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            method,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 132,
                        child: Text(
                          'Payment Order Id:',
                          style: TextStyle(color: Colors.black54, fontSize: 14),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _copyValue(
                              context, 'Payment Order Id', paymentOrderId),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.copy,
                                size: 15,
                                color: Colors.black54,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  paymentOrderId,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 132,
                        child: Text(
                          'Order number:',
                          style: TextStyle(color: Colors.black54, fontSize: 14),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _copyValue(
                              context, 'Order number', orderNumber),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.copy,
                                size: 15,
                                color: Colors.black54,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  orderNumber,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                       ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Order time:',
                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      Text(
                        orderTime,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Payment time:',
                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      Text(
                        paymentTime,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: GestureDetector(
                      onTap: onContactUs,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Have problems? Contact us',
                            style: TextStyle(
                              color: Color(0xFF2563EB),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: Color(0xFF2563EB),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RechargeContactUsScreen extends StatefulWidget {
  final Map record;
  final void Function(Map complaintPayload)? onSubmitted;

  const _RechargeContactUsScreen({
    required this.record,
    this.onSubmitted,
  });

  @override
  State<_RechargeContactUsScreen> createState() => _RechargeContactUsScreenState();
}

class _RechargeContactUsScreenState extends State<_RechargeContactUsScreen> {
  String _feedbackType = 'Recharged not received';
  String _selectedPaymentMethod = '';

  void _pickFeedbackType() {
    SettingsHubStore.instance.triggerAlertFeedback(playSound: true, vibrate: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'Recharged not received',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _feedbackType == 'Recharged not received'
                        ? const Color(0xFF111827)
                        : Colors.black87,
                    fontSize: 15,
                    fontWeight: _feedbackType == 'Recharged not received'
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                onTap: () {
                  setState(() {
                    _feedbackType = 'Recharged not received';
                  });
                  Navigator.pop(ctx);
                },
              ),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              ListTile(
                title: const Text(
                  'Cancel',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 15),
                ),
                onTap: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }

  void _pickPaymentMethod() {
    SettingsHubStore.instance.triggerAlertFeedback(playSound: true, vibrate: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text(
                  'google pay',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black87, fontSize: 15),
                ),
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = 'google pay';
                  });
                  Navigator.pop(ctx);
                },
              ),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              ListTile(
                title: const Text(
                  'others',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black87, fontSize: 15),
                ),
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = 'others';
                  });
                  Navigator.pop(ctx);
                },
              ),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              ListTile(
                title: const Text(
                  'Cancel',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 15),
                ),
                onTap: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }

  void _submitComplaint() {
    if (_selectedPaymentMethod.isEmpty) return;

    final payload = {
      'feedbackType': _feedbackType,
      'paymentMethod': _selectedPaymentMethod,
      'orderNumber': '${widget.record['orderNumber']}',
      'paymentOrderId': '${widget.record['paymentOrderId']}',
      'amount': '${widget.record['amount']}',
      'coins': '${widget.record['coins']}',
      'userId': SettingsHubStore.instance.activeUserId,
      'userName': SettingsHubStore.instance.activeUserName,
      'submittedAt': DateTime.now().toIso8601String(),
    };

    if (widget.onSubmitted != null) {
      widget.onSubmitted!(payload);
    }

    SettingsHubStore.instance.triggerAlertFeedback(playSound: true, vibrate: true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Complaint submitted successfully'),
        duration: Duration(seconds: 2),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _selectedPaymentMethod.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 28, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Contact us',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '* 1. Feedback type:',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: _pickFeedbackType,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _feedbackType,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 15,
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.black45),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              '* 2. payment method:',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: _pickPaymentMethod,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedPaymentMethod.isEmpty
                          ? 'Please enter payment method'
                          : _selectedPaymentMethod,
                      style: TextStyle(
                        color: _selectedPaymentMethod.isEmpty
                            ? Colors.black38
                            : Colors.black87,
                        fontSize: 15,
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.black45),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),
            Center(
              child: SizedBox(
                width: 170,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canSubmit
                        ? const Color(0xFF2563EB)
                        : const Color(0xFFD1D5DB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  onPressed: canSubmit ? _submitComplaint : null,
                  child: const Text(
                    'Submit',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
                      
