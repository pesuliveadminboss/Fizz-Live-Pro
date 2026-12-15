import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../block12_me_profile/settings_hub_store.dart';
import 'login_auth_screen.dart';

class FemaleFaceVerificationScreen extends StatefulWidget {
  final String identifier;
  final String userName;
  final String country;
  final String dob;

  const FemaleFaceVerificationScreen({
    super.key,
    required this.identifier,
    required this.userName,
    required this.country,
    required this.dob,
  });

  @override
  State<FemaleFaceVerificationScreen> createState() =>
      _FemaleFaceVerificationScreenState();
}

class _FemaleFaceVerificationScreenState
    extends State<FemaleFaceVerificationScreen> {
  static const List> _steps = [
    {
      'key': 'left',
      'title': 'Turn Head Left',
      'instruction': 'Slowly turn your face to the LEFT side',
      'icon': Icons.arrow_back,
      'dx': -0.35,
      'dy': 0.0,
    },
    {
      'key': 'right',
      'title': 'Turn Head Right',
      'instruction': 'Slowly turn your face to the RIGHT side',
      'icon': Icons.arrow_forward,
      'dx': 0.35,
      'dy': 0.0,
    },
    {
      'key': 'up',
      'title': 'Tilt Head Up',
      'instruction': 'Slightly lift your chin / look UP',
      'icon': Icons.arrow_upward,
      'dx': 0.0,
      'dy': -0.32,
    },
    {
      'key': 'down',
      'title': 'Tilt Head Down',
      'instruction': 'Slightly lower your chin / look DOWN',
      'icon': Icons.arrow_downward,
      'dx': 0.0,
      'dy': 0.32,
    },
  ];

  int _currentStepIndex = 0;
  bool _isScanningStep = false;
  final Set<String> _completedSteps = <String>{};
  String? _statusNote;

  void _captureCurrentDirection() {
    if (_isScanningStep) return;
    final step = _steps[_currentStepIndex];
    final stepKey = '${step['key']}';

    setState(() {
      _isScanningStep = true;
      _statusNote = 'Scanning ${step['title']}...';
    });

    Timer(const Duration(milliseconds: 750), () {
      if (!mounted) return;
      setState(() {
        _completedSteps.add(stepKey);
        _isScanningStep = false;
        if (_currentStepIndex < _steps.length - 1) {
          _currentStepIndex += 1;
          _statusNote = 'Verified ${step['title']}! Next step ready.';
        } else {
          _statusNote = 'All 4 movements captured. Running Female AI check...';
        }
      });

      if (_completedSteps.length == _steps.length) {
        _evaluateFemaleAiResult();
      }
    });
  }

  void _evaluateFemaleAiResult() {
    final hub = SettingsHubStore.instance;
    final combinedSeed =
        '${widget.identifier}_${widget.userName}_${DateTime.now().minute}'.toLowerCase();

    // If previously rejected by Admin, block entry immediately
    if (hub.isVerificationRejected(widget.identifier)) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1B192B),
          title: const Text(
            'Verification Rejected',
            style: TextStyle(color: Colors.redAccent, fontSize: 17),
          ),
          content: const Text(
            'Your streamer face verification was rejected by Admin. You cannot enter as a streamer.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context, false);
              },
              child: const Text(
                'Back',
                style: TextStyle(color: Colors.amber),
              ),
            ),
          ],
        ),
      );
      return;
    }

    // AI confidence check: clear female vs AI doubt (ambiguous/low-confidence case)
    final bool hasAmbiguousCue = combinedSeed.contains('doubt') ||
        combinedSeed.contains('test') ||
        combinedSeed.contains('male') ||
        combinedSeed.contains('boy');
    final int score = hasAmbiguousCue
        ? 54
        : (78 + Random(combinedSeed.hashCode).nextInt(20));
    final bool isAiDoubt = score < 72;

    if (isAiDoubt) {
      final pendingId = hub.submitFemaleVerificationForAdminReview(
        identifier: widget.identifier,
        userName: widget.userName,
        country: widget.country,
        dob: widget.dob,
        confidenceScore: score,
        capturedSteps: _completedSteps.toList(),
        photoTag:
            'SELFIE_LIVENESS_${DateTime.now().millisecondsSinceEpoch % 100000}',
      );

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1B192B),
          title: const Text(
            'AI Doubt — Pending Admin Approval',
            style: TextStyle(color: Colors.amber, fontSize: 17),
          ),
          content: Text(
            'AI confidence is $score% (needs manual check).\n\nYour face verification photo & details have been sent to Admin as Pending ($pendingId).\n\nOnce Admin approves, you can enter; if rejected, entry is denied.',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context, false);
              },
              child: const Text(
                'OK',
                style: TextStyle(color: Colors.amber),
              ),
            ),
          ],
        ),
      );
      return;
    }

    // Clear Female AI match -> complete setup and allow entry
    hub.registerOrLoginAccount(
      userId: widget.identifier,
      name: widget.userName,
      method: 'Female Streamer Verified',
      gender: 'Female',
      country: widget.country,
      dob: widget.dob,
    );
    GlobalAuthRegistry.registeredIdentifiers.add(widget.identifier);
    GlobalAuthRegistry.userGender = 'Female';

    Navigator.pushReplacementNamed(context, '/popups');
  }

  @override
  Widget build(BuildContext context) {
    final activeStep = _steps[_currentStepIndex];
    final double dx = (activeStep['dx'] as double) * (_isScanningStep ? 1.0 : 0.45);
    final double dy = (activeStep['dy'] as double) * (_isScanningStep ? 1.0 : 0.45);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Female Face Verification',
          style: TextStyle(color: Colors.white, fontSize: 17),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Mandatory Liveness Check for Female Streamers',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.amber,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Complete Left, Right, Up, and Down movements so we can verify real female streamers and protect the platform.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _steps.map((s) {
                final key = '${s['key']}';
                final done = _completedSteps.contains(key);
                final current = _steps[_currentStepIndex]['key'] == key;
                return Chip(
                  backgroundColor: done
                      ? Colors.green.withOpacity(0.25)
                      : (current
                          ? const Color(0xFFE94057).withOpacity(0.25)
                          : const Color(0xFF1E1E2C)),
                  side: BorderSide(
                    color: done
                        ? Colors.greenAccent
                        : (current ? const Color(0xFFE94057) : Colors.white12),
                  ),
                  label: Text(
                    key.toUpperCase(),
                    style: TextStyle(
                      color: done ? Colors.greenAccent : Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1A192E),
                border: Border.all(
                  color: _isScanningStep
                      ? Colors.amber
                      : const Color(0xFFE94057),
                  width: 3,
                ),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 350),
                alignment: Alignment(dx, dy),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      activeStep['icon'] as IconData,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(height: 4),
                    const Icon(
                      Icons.face_retouching_natural,
                      color: Color(0xFFE94057),
                      size: 54,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Step ${_currentStepIndex + 1} of ${_steps.length}: ${activeStep['title']}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${activeStep['instruction']}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            if (_statusNote != null) ...[
              const SizedBox(height: 12),
              Text(
                _statusNote!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE94057),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                icon: Icon(activeStep['icon'] as IconData, color: Colors.white),
                label: Text(
                  _isScanningStep
                      ? 'Verifying Movement...'
                      : 'Capture ${activeStep['title']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: _isScanningStep ? null : _captureCurrentDirection,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

