import 'package:flutter/material.dart';
import 'settings_hub_store.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final String contactEmail;

  const PrivacyPolicyScreen({
    super.key,
    this.contactEmail = 'fizzliveproadmin@gmail.com',
  });

  static const String _effectiveDate = 'December 2026';

  static const String _introText =
      'Thank you for choosing Fizz Live Pro. We value your trust and are committed to protecting your privacy while providing an interactive live streaming, party room, match, and messaging platform for adults (18+). This Privacy Policy explains how we collect, use, share, and safeguard information when you use Fizz Live Pro.\n\n'
      'By using Fizz Live Pro, you acknowledge that you have read and understood this Privacy Policy and agree to the handling of information as described below. We may update this Privacy Policy periodically as our features or requirements evolve, and any significant updates will be made available inside the app. Continuing to use Fizz Live Pro after updates means you accept the revised policy.';

  List _sections() {
    return [
      {
        'title': '1. Information We Collect',
        'body':
            'When you use Fizz Live Pro, we may collect and process the following information:\n\n'
            '1.1 Personal Information\n'
            '- Account Information: Username, login identifier, phone number, email address, or guest/fast-login session details used for account access, sync, and support.\n'
            '- Profile Information: Profile photo, display name, gender, age/date of birth confirmation, bio, and preferences you choose to provide.\n'
            '- Virtual Economy & Transaction Records: Details of gems, beans, monthly cards, gifts, and in-app activity records used to manage your balance and account history.\n\n'
            '1.2 Usage Data\n'
            '- Feed & Stream Interactions: Streamers, party rooms, match sessions, likes, favorites, and content you view or interact with.\n'
            '- Messaging & Calls: Chat messages, timestamps, call/room session metadata, and interaction history exchanged on the platform.\n'
            '- App Preferences & Safety Actions: Selected app language, icon style, notification sound/vibration settings, and users placed on your blocklist.\n\n'
            '1.3 Device Information\n'
            '- Technical details such as device model, operating system version, IP address, app crash/performance logs, and optional location access if permitted by you.\n\n'
            '1.4 Cookies and Local Storage\n'
            '- Local storage, session tokens, and preferences stored on your device to keep you signed in, remember settings, support multi-account switching, and improve performance.',
      },
      {
        'title': '2. How We Use Your Information',
        'body':
            'We use collected information for the following purposes:\n\n'
            '2.1 Service Provision\n'
            '- To run live streaming, party rooms, matching, private chat, blocklist filtering, and multi-account synchronization.\n'
            '- To manage virtual balances, rewards, and account notifications.\n\n'
            '2.2 Personalization\n'
            '- To show relevant streams, rooms, profiles, and interface settings tailored to your preferences and selected language.\n\n'
            '2.3 Communication\n'
            '- To send account updates, security notices, support responses, and optional feature/promotional updates.\n\n'
            '2.4 Legal Compliance & Platform Safety\n'
            '- To comply with applicable laws, prevent fraud or abuse, enforce platform rules, and protect the rights and safety of users and the platform.\n\n'
            '2.5 Performance & Analytics\n'
            '- To monitor app stability, fix errors, optimize loading speed, and improve features.',
      },
      {
        'title': '3. How We Share Your Information',
        'body':
            'We do not sell your personal data to third parties. We may share information only in these cases:\n\n'
            '3.1 With Streamers and Other Users\n'
            '- When you join chats, live rooms, party rooms, or calls, your profile name, avatar, messages, gifts, and interactions may be visible to participants or streamers in that session.\n\n'
            '3.2 With Service Providers\n'
            '- With trusted infrastructure, cloud storage, analytics, and payment/service partners strictly as needed to operate app features under appropriate safeguards.\n\n'
            '3.3 Legal and Safety Requirements\n'
            '- When required by law, court/government request, or when necessary in good faith to prevent fraud, abuse, or harm to users and the platform.\n\n'
            '3.4 Business Changes\n'
            '- In connection with a merger, restructuring, transfer, or business transition, with reasonable notice where appropriate.',
      },
      {
        'title': '4. How We Protect Your Information',
        'body':
            'We use reasonable technical and organizational measures—including access controls, encrypted connections/storage where applicable, routine security checks, and incident response procedures—to help protect user data. Because no internet transmission or storage method is completely risk-free, users should also keep their device and login credentials secure.',
      },
      {
        'title': '5. Third-Party Services & SDKs',
        'body':
            'Certain features or crash/diagnostics tools may rely on third-party libraries or service providers that process technical device, network, or performance information in accordance with their own privacy terms and platform operation needs.',
      },
      {
        'title': '6. Account Deletion & Cache Management',
        'body':
            'You can manage your cache or delete your account from within the app (Me > Settings > Clean Cache or Delete account). Deleting an account removes active account profile data from normal app use, while limited transaction, security, or legal records may be retained where required for compliance or dispute resolution.',
      },
      {
        'title': '7. Age Restriction (18+ Only)',
        'body':
            'Fizz Live Pro is strictly intended for users aged 18 and above. We do not knowingly collect personal information from anyone under 18. If an account belonging to someone under 18 is identified, it will be restricted or removed.',
      },
      {
        'title': '8. Changes to This Privacy Policy',
        'body':
            'We may revise this Privacy Policy from time to time. Updated versions will be posted within Fizz Live Pro, and your continued use of the app indicates acceptance of the updated terms.',
      },
      {
        'title': '9. Contact Us',
        'body':
            'If you have questions, feedback, or privacy requests regarding Fizz Live Pro, please contact us at:\n'
            'Email: $contactEmail',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final hub = SettingsHubStore.instance;
    final items = _sections();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          hub.tr('privacy_policy'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1B192B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Privacy Policy',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Effective Date: $_effectiveDate',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  _introText,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((sec) {
            final secMap = sec as Map;
            final secTitle = '${secMap['title']}';
            final secBody = '${secMap['body']}';
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF161426),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    secTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    secBody,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.48,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
