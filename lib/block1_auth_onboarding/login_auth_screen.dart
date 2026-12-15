import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_auth_providers.dart';
import 'profile_setup_screen.dart';
import '../block12_me_profile/admin_access_guard.dart';
import '../block12_me_profile/settings_hub_store.dart';

class GlobalAuthRegistry {
  static final Set registeredIdentifiers = {};
  static String userGender = 'Female';
}

class LoginAuthScreen extends StatefulWidget {
  const LoginAuthScreen({super.key});

  @override
  State createState() => _LoginAuthScreenState();
}

class _LoginAuthScreenState extends State {
  bool _isAgreementChecked = false;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  bool _isGoogleSigningIn = false;

  @override
  void initState() {
    super.initState();
    _checkExistingLogin();
  }

  // Check if user has already completed profile previously using SharedPreferences
  Future _checkExistingLogin() async {
    final prefs = await SharedPreferences.getInstance();
    bool isProfileCompleted = prefs.getBool('is_profile_completed') ?? false;

    if (isProfileCompleted) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/main_shell');
    }
  }

  Future _completeGoogleContinue(Map analyzed) async {
    if (!_isAgreementChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please click agree to User Agreement and Privacy Policy!',
          ),
        ),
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
            'Please click agree to User Agreement and Privacy Policy!',
          ),
        ),
      );
      return;
    }

    final bool isAdminMatched =
        AdminAccessGuard.instance.evaluateLoginEmail(identifier);

    final prefs = await SharedPreferences.getInstance();
    bool isProfileCompleted = prefs.getBool('is_profile_completed') ?? false;
    bool isAlreadyRegistered =
        GlobalAuthRegistry.registeredIdentifiers.contains(identifier);

    final String defaultLabelName = type == 'guest'
        ? 'Guest 001'
        : (type == 'google'
            ? 'Google User'
            : (type == 'phone' ? identifier : 'Fast User'));
    final String methodLabel = type == 'guest'
        ? 'Guest'
        : (type == 'google'
            ? 'Google'
            : (type == 'phone' ? 'Phone' : 'Fast Login'));

    // One-time device setup: once profile setup is completed on this device or
    // identifier is already registered / admin, skip setup screen on future logins.
    if (isAdminMatched || isAlreadyRegistered || isProfileCompleted) {
      if (!isAdminMatched) {
        SettingsHubStore.instance.registerOrLoginAccount(
          userId: identifier,
          name: defaultLabelName,
          method: methodLabel,
          gender: GlobalAuthRegistry.userGender,
        );
      }
      await prefs.setBool('is_profile_completed', true);
      GlobalAuthRegistry.registeredIdentifiers.add(identifier);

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
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfileSetupScreen(
            identifier: identifier,
            defaultName: defaultLabelName,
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

  Future _showGooglePicker() async {
    await LoginAuthProviders.instance.signInWithGoogle(
      context: context,
      googleSignIn: _googleSignIn,
      isAgreementChecked: _isAgreementChecked,
      isGoogleSigningIn: _isGoogleSigningIn,
      onSigningStateChanged: (signingIn) {
        if (mounted) {
          setState(() => _isGoogleSigningIn = signingIn);
        }
      },
      onGoogleAccountReady: (analyzed) => _completeGoogleContinue(analyzed),
    );
  }

  void _showPhoneOtpModal() {
    LoginAuthProviders.instance.showPhoneOtpModal(
      context: context,
      onPhoneVerified: (fullPhone) => _handleLoginAction('phone', fullPhone),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
                top: 30, left: 20, child: _circleBubble(Colors.pink, 'A')),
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
