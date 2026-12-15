
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_setup_screen.dart';
import '../block12_me_profile/admin_access_guard.dart';
import '../block12_me_profile/settings_hub_store.dart';

class GlobalAuthRegistry {
  static final Set<String> registeredIdentifiers = {};
  static String userGender = 'Female';
}

class LoginAuthScreen extends StatefulWidget {
  const LoginAuthScreen({super.key});

  @override
  State<LoginAuthScreen> createState() => _LoginAuthScreenState();
}

class _LoginAuthScreenState extends State<LoginAuthScreen> {
  bool _isAgreementChecked = false;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  bool _isGoogleSigningIn = false;

  static const List> _countryCodes = [
    {'flag': '🇮🇳', 'name': 'India', 'code': '+91'},
    {'flag': '🇺🇸', 'name': 'United States', 'code': '+1'},
    {'flag': '🇬🇧', 'name': 'United Kingdom', 'code': '+44'},
    {'flag': '🇦🇪', 'name': 'UAE', 'code': '+971'},
    {'flag': '🇸🇬', 'name': 'Singapore', 'code': '+65'},
    {'flag': '🇲🇾', 'name': 'Malaysia', 'code': '+60'},
    {'flag': '🇱🇰', 'name': 'Sri Lanka', 'code': '+94'},
    {'flag': '🇦🇺', 'name': 'Australia', 'code': '+61'},
    {'flag': '🇨🇦', 'name': 'Canada', 'code': '+1'},
    {'flag': '🇩🇪', 'name': 'Germany', 'code': '+49'},
    {'flag': '🇫🇷', 'name': 'France', 'code': '+33'},
    {'flag': '🇯🇵', 'name': 'Japan', 'code': '+81'},
    {'flag': '🇸🇦', 'name': 'Saudi Arabia', 'code': '+966'},
    {'flag': '🇶🇦', 'name': 'Qatar', 'code': '+974'},
    {'flag': '🇵🇰', 'name': 'Pakistan', 'code': '+92'},
    {'flag': '🇧🇩', 'name': 'Bangladesh', 'code': '+880'},
    {'flag': '🇳🇵', 'name': 'Nepal', 'code': '+977'},
  ];

  @override
  void initState() {
    super.initState();
    _checkExistingLogin();
  }

  // Check if user has already completed profile previously using SharedPreferences
  Future<void> _checkExistingLogin() async {
    final prefs = await SharedPreferences.getInstance();
    bool isProfileCompleted = prefs.getBool('is_profile_completed') ?? false;

    if (isProfileCompleted) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/main_shell');
    }
  }

  Map _analyzeGoogleAccount(
    String rawEmail, {
    String? displayName,
    String? providerId,
  }) {
    final email = rawEmail.trim().toLowerCase();
    final isAdmin = AdminAccessGuard.instance.isAdminEmail(email);

    final localPart = email.contains('@') ? email.split('@').first : email;
    final cleanTokens = localPart
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), ' ')
        .split(RegExp(r'[._-\s]+'))
        .where((p) => p.isNotEmpty)
        .toList();

    String derivedName = 'Google User';
    if (displayName != null && displayName.trim().isNotEmpty) {
      derivedName = displayName.trim();
    } else if (isAdmin) {
      derivedName = 'Fizz Admin';
    } else if (cleanTokens.isNotEmpty) {
      derivedName = cleanTokens
          .map((w) => w.length == 1
              ? w.toUpperCase()
              : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
    }

    String derivedGender = 'Male';
    final lowerAll = '$email $derivedName'.toLowerCase();
    if (lowerAll.contains('female') ||
        lowerAll.contains('sara') ||
        lowerAll.contains('priya') ||
        lowerAll.contains('ananya') ||
        lowerAll.contains('kavya') ||
        lowerAll.contains('divya')) {
      derivedGender = 'Female';
    }

    int hashVal = 17;
    for (var i = 0; i < email.length; i++) {
      hashVal = (hashVal * 31 + email.codeUnitAt(i)) % 900000;
    }
    final generatedUserId = isAdmin
        ? 'admin_fizz_001'
        : (providerId != null && providerId.isNotEmpty
            ? 'ggl_${providerId.length > 8 ? providerId.substring(0, 8) : providerId}'
            : 'fizz_${100000 + hashVal}');

    return {
      'email': email,
      'name': derivedName,
      'gender': derivedGender,
      'dob': '1998-06-15 (18+)',
      'userId': generatedUserId,
      'isAdmin': isAdmin,
    };
  }

  Future<void> _completeGoogleContinue(Map analyzed) async {
    if (!_isAgreementChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Please click agree to User Agreement and Privacy Policy!')),
      );
      return;
    }

    final email = '${analyzed['email']}';
    final name = '${analyzed['name']}';
    final gender = '${analyzed['gender']}';
    final userId = '${analyzed['userId']}';
    final isAdmin = analyzed['isAdmin'] == true;

    GlobalAuthRegistry.userGender = gender;
    SettingsHubStore.instance.registerOrLoginAccount(
      userId: userId,
      name: name,
      method: 'Google',
      gender: gender,
    );

    final matchedAdmin = AdminAccessGuard.instance.evaluateLoginEmail(
      email,
      displayName: name,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_profile_completed', true);
    GlobalAuthRegistry.registeredIdentifiers.add(email);

    if (!mounted) return;

    if (isAdmin || matchedAdmin) {
      Navigator.pushReplacementNamed(context, '/main_shell');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminControlPanelScreen()),
        );
      });
      return;
    }

    Navigator.pushReplacementNamed(context, '/main_shell');
  }

  void _handleLoginAction(String type, String identifier) async {
    if (!_isAgreementChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Please click agree to User Agreement and Privacy Policy!')),
      );
      return;
    }

    final bool isAdminMatched =
        AdminAccessGuard.instance.evaluateLoginEmail(identifier);

    final prefs = await SharedPreferences.getInstance();
    bool isProfileCompleted = prefs.getBool('is_profile_completed') ?? false;
    bool isAlreadyRegistered =
        GlobalAuthRegistry.registeredIdentifiers.contains(identifier);

    // If already registered and profile is completed, skip profile setup for returning users
    if ((isAlreadyRegistered || isProfileCompleted) && type != 'fast') {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/main_shell');
      if (isAdminMatched) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final navContext = navigatorKeyContext();
          if (navContext != null) {
            Navigator.push(
              navContext,
              MaterialPageRoute(builder: (_) => const AdminControlPanelScreen()),
            );
          }
        });
      }
    } else {
      // Mark profile as completed after setup
      await prefs.setBool('is_profile_completed', true);
      GlobalAuthRegistry.registeredIdentifiers.add(identifier);

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfileSetupScreen(
            identifier: identifier,
            defaultName: type == 'guest'
                ? 'Guest 001'
                : (type == 'google' ? 'Google User' : 'Fast User'),
          ),
        ),
      );
      if (isAdminMatched && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminControlPanelScreen()),
        );
      }
    }
  }

  BuildContext? navigatorKeyContext() {
    return mounted ? context : null;
  }

  Future<void> _showGooglePicker() async {
    if (!_isAgreementChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Please click agree to User Agreement and Privacy Policy!')),
      );
      return;
    }

    if (_isGoogleSigningIn) return;
    setState(() => _isGoogleSigningIn = true);

    try {
      try {
        await _googleSignIn.signOut();
      } catch (_) {}

      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (!mounted) return;

      if (account != null) {
        final analyzed = _analyzeGoogleAccount(
          account.email,
          displayName: account.displayName,
          providerId: account.id,
        );
        await _completeGoogleContinue(analyzed);
        return;
      }
    } catch (_) {
      // Fallback sheet if google-services.json is not yet configured in trial build
    } finally {
      if (mounted) {
        setState(() => _isGoogleSigningIn = false);
      }
    }

    if (!mounted) return;
    _showFallbackGoogleAccountSheet();
  }

  void _showFallbackGoogleAccountSheet() {
    final accounts = [
      'fizzliveproadmin@gmail.com',
      'user.account@gmail.com',
      'streamer.host@gmail.com',
    ];
    String chosenEmail = accounts[1];
    final customEmailCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E2C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final activeEmail = customEmailCtrl.text.trim().isNotEmpty
              ? customEmailCtrl.text.trim()
              : chosenEmail;
          final analyzed = _analyzeGoogleAccount(activeEmail);

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose Google Account',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...accounts.map((accEmail) {
                  final info = _analyzeGoogleAccount(accEmail);
                  final isSelected = customEmailCtrl.text.trim().isEmpty &&
                      chosenEmail == accEmail;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.white12,
                      child: Text(
                        accEmail[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      accEmail,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    subtitle: Text(
                      '${info['name']} • ${info['gender']} • ID: ${info['userId']}',
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 11),
                    ),
                    trailing: Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: isSelected ? const Color(0xFFE94057) : Colors.white38,
                    ),
                    onTap: () {
                      setSheetState(() {
                        customEmailCtrl.clear();
                        chosenEmail = accEmail;
                      });
                    },
                  );
                }),
                const SizedBox(height: 8),
                TextField(
                  controller: customEmailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Or type Google email',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF141420),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (_) => setSheetState(() {}),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141420),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Analyzed: ${analyzed['name']} • ${analyzed['gender']} • DOB: ${analyzed['dob']} • ID: ${analyzed['userId']}',
                    style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE94057),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(23),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _completeGoogleContinue(analyzed);
                    },
                    child: const Text(
                      'Continue',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showPhoneOtpModal() {
    final phoneController = TextEditingController();
    final otpController = TextEditingController();
    Map<String, String> selectedCountry = _countryCodes.first;
    bool otpSent = false;
    int secondsLeft = 0;
    String generatedOtp = '';
    String? errorMsg;
    Timer? countdownTimer;

    void startTimer(StateSetter setDialogState) {
      countdownTimer?.cancel();
      setDialogState(() {
        secondsLeft = 30;
      });
      countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (secondsLeft <= 1) {
          timer.cancel();
          setDialogState(() {
            secondsLeft = 0;
          });
        } else {
          setDialogState(() {
            secondsLeft -= 1;
          });
        }
      });
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          void sendOtp() {
            final cleanPhone =
                phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
            if (cleanPhone.length < 6) {
              setDialogState(() {
                errorMsg = 'Please enter a valid mobile number';
              });
              return;
            }
            generatedOtp = (1000 + Random().nextInt(9000)).toString();
            final fullNumber = '${selectedCountry['code']}$cleanPhone';
            setDialogState(() {
              otpSent = true;
              errorMsg = null;
            });
            startTimer(setDialogState);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('OTP sent to $fullNumber (OTP: $generatedOtp)')),
            );
          }

          return WillPopScope(
            onWillPop: () async {
              countdownTimer?.cancel();
              return true;
            },
            child: AlertDialog(
              backgroundColor: const Color(0xFF1E1E2C),
              title: Text(
                otpSent ? 'Enter OTP Code' : 'Phone Number Login',
                style: const TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141420),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton>(
                            value: selectedCountry,
                            dropdownColor: const Color(0xFF1E1E2C),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                            onChanged: otpSent
                                ? null
                                : (val) {
                                    if (val != null) {
                                      setDialogState(() {
                                        selectedCountry = val;
                                      });
                                    }
                                  },
                            items: _countryCodes.map((c) {
                              return DropdownMenuItem>(
                                value: c,
                                child: Text(
                                  '${c['flag']} ${c['code']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: phoneController,
                          enabled: !otpSent,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            hintText: 'Enter Mobile Number',
                            hintStyle: TextStyle(color: Colors.white54),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (otpSent) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: otpController,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        counterText: '',
                        hintText: 'Enter OTP',
                        hintStyle: TextStyle(color: Colors.white54),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                        secondsLeft > 0
                              ? 'Resend in ${secondsLeft}s'
                              : 'OTP not received?',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                        TextButton(
                          onPressed: secondsLeft == 0 ? sendOtp : null,
                          child: Text(
                            'Resend OTP',
                            style: TextStyle(
                              color: secondsLeft == 0
                                  ? const Color(0xFFE94057)
                                  : Colors.white38,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (errorMsg != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      errorMsg!,
                      style: const TextStyle(
                        color: Color(0xFFFF6B81),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: const BorderSide(color: Colors.white24),
                          ),
                          onPressed: () {
                            countdownTimer?.cancel();
                            Navigator.pop(ctx);
                          },
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE94057),
                          ),
                          onPressed: () {
                            if (!otpSent) {
                              sendOtp();
                            } else {
                              final entered = otpController.text.trim();
                              if (entered.isEmpty || entered != generatedOtp) {
                                setDialogState(() {
                                  errorMsg = 'Valid OTP is required to enter';
                                });
                                return;
                              }
                              countdownTimer?.cancel();
                              final cleanPhone = phoneController.text
                                  .replaceAll(RegExp(r'[^0-9]'), '');
                              final fullPhone =
                                  '${selectedCountry['code']}$cleanPhone';
                              Navigator.pop(ctx);
                              _handleLoginAction('phone', fullPhone);
                            }
                          },
                          child: Text(
                            otpSent ? 'Verify & Enter' : 'Get OTP',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(top: 30, left: 20, child: _circleBubble(Colors.pink, 'A')),
            Positioned(
                top: 50, right: 30, child: _circleBubble(Colors.purple, 'B')),
            Positioned(
                top: 140, left: 70, child: _circleBubble(Colors.deepOrange, 'C')),
            Positioned(
                top: 120,
                right: 60,
                child: _circleBubble(Colors.pinkAccent, 'D')),
            Positioned(
                top: 240, left: 40, child: _circleBubble(Colors.redAccent, 'E')),
            Positioned(
                top: 220,
                right: 90,
                child: _circleBubble(Colors.purpleAccent, 'F')),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE94057),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25)),
                        ),
                        onPressed: () =>
                            _handleLoginAction('fast', 'fast_user_unique_id'),
                        child: const Text('Fast Login',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('or',
                        style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const CircleAvatar(
                              backgroundColor: Colors.white12,
                              child: Text('G',
                                  style: TextStyle(color: Colors.white))),
                          onPressed: _showGooglePicker,
                        ),
                        const SizedBox(width: 25),
                        IconButton(
                          icon: const CircleAvatar(
                              backgroundColor: Colors.white12,
                              child: Icon(Icons.phone,
                                  color: Colors.white, size: 18)),
                          onPressed: _showPhoneOtpModal,
                        ),
                        const SizedBox(width: 25),
                        IconButton(
                          icon: const CircleAvatar(
                              backgroundColor: Colors.white12,
                              child: Icon(Icons.person,
                                  color: Colors.white, size: 18)),
                          onPressed: () =>
                              _handleLoginAction('guest', 'Guest_001'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Checkbox(
                          value: _isAgreementChecked,
                          activeColor: const Color(0xFFE94057),
                          onChanged: (val) => setState(
                              () => _isAgreementChecked = val ?? false),
                        ),
                        const Text(
                            'Agree to User Agreement and Privacy Policy',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text('Having login issues? Find help',
                        style: TextStyle(
                            color: Color(0xFFE94057),
                            fontSize: 11,
                            decoration: TextDecoration.underline)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleBubble(Color color, String label) {
    return Container(
      width: 65,
      height: 65,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
        color: Colors.white24,
      ),
      child: Center(
        child: Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
      ),
    );
  }
}
