import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SettingsHubStore {
  SettingsHubStore._();

  static final SettingsHubStore instance = SettingsHubStore._();

  final ValueNotifier<String> selectedLanguage =
      ValueNotifier<String>('English');

  final ValueNotifier<String> selectedIconStyle =
      ValueNotifier<String>('Classic Neon');

  final ValueNotifier<bool> notificationSoundEnabled =
      ValueNotifier<bool>(true);

  final ValueNotifier<bool> notificationVibrationEnabled =
      ValueNotifier<bool>(true);

  final ValueNotifier<String> cacheSizeLabel =
      ValueNotifier<String>('170.75 MB');

  final ValueNotifier<int> stateRevision = ValueNotifier<int>(0);

  // Blocked users list: each item is a Map with 'id', 'name', 'reason'
  final List blockedUsers = [
    {
      'id': 'user_block_01',
      'name': 'SpamUser_09',
      'reason': 'Repeated messages',
    },
    {
      'id': 'user_block_02',
      'name': 'FakeBot_21',
      'reason': 'Unwanted calls',
    },
  ];

  // Saved accounts in this device
  final List savedAccounts = [
    {
      'userId': 'user_chandran_007',
      'name': 'Chandran S',
      'method': 'Phone / Fast Login',
      'gender': 'Male',
      'likedIds': ['streamer_1', 'streamer_2'],
      'favoriteIds': ['streamer_1'],
    },
  ];

  // Backup vault keyed by userId so Clean Cache + ID restore brings back old data
  final Map accountBackupVault = {
    'user_chandran_007': {
      'userId': 'user_chandran_007',
      'name': 'Chandran S',
      'method': 'Phone / Fast Login',
      'gender': 'Male',
      'likedIds': ['streamer_1', 'streamer_2'],
      'favoriteIds': ['streamer_1'],
    },
  };

  String activeUserId = 'user_chandran_007';
  String activeUserName = 'Chandran S';
  String activeLoginMethod = 'Phone / Fast Login';
  String activeGender = 'Male';
  List activeLikedIds = ['streamer_1', 'streamer_2'];
  List activeFavoriteIds = ['streamer_1'];

  // Indian state languages + requested global languages
  final List appLanguages = [
    'English',
    'Tamil (தமிழ்)',
    'Telugu (తెలుగు)',
    'Kannada (ಕನ್ನಡ)',
    'Malayalam (മലയാളம்)',
    'Hindi (हिन्दी)',
    'Marathi (मराठी)',
    'Gujarati (ગુજરાતી)',
    'Bengali - India (বাংলা)',
    'Bengali - Bangladesh (বাংলা - BD)',
    'Punjabi (ਪੰਜਾਬੀ)',
    'Odia (ଓଡ଼ିଆ)',
    'Assamese (অসমীয়া)',
    'Urdu - Pakistan (اردو)',
    'Chinese (中文)',
    'Filipino / Tagalog',
    'Russian (Русский)',
    'Bhojpuri (भोजपुरी)',
    'Konkani (कोंकणी)',
    'Maithili (मैथिली)',
    'Dogri (डोगरी)',
    'Kashmiri (कॉशुर)',
    'Manipuri (মৈতৈলোন্)',
    'Nepali (नेपाली)',
    'Rajasthani (राजस्थानी)',
    'Sindhi (سنڌي)',
    'Santali (ᱥᱟᱱᱛᱟᱲᱤ)',
  ];

  // 5 Icon Styles
  final List iconStyles = [
    {
      'name': 'Classic Neon',
      'subtitle': 'Signature violet & pink glow',
      'colorValue': 0xFF8B5CF6,
    },
    {
      'name': 'Royal Gold',
      'subtitle': 'Luxury gold crown edition',
      'colorValue': 0xFFF59E0B,
    },
    {
      'name': 'Cyber Purple',
      'subtitle': 'Deep electric night style',
      'colorValue': 0xFF6366F1,
    },
    {
      'name': 'Rose Velvet',
      'subtitle': 'Soft rose & neon accent',
      'colorValue': 0xFFEC4899,
    },
    {
      'name': 'Emerald Pulse',
      'subtitle': 'Fresh emerald live badge',
      'colorValue': 0xFF10B981,
    },
  ];

  void _bump() {
    stateRevision.value = stateRevision.value + 1;
  }

  String tr(String key) {
    final lang = selectedLanguage.value;
    final bool isTamil = lang.startsWith('Tamil');
    final bool isHindi = lang.startsWith('Hindi');

    final Map englishMap = {
      'settings': 'Settings',
      'app_language': 'App language',
      'change_icon': 'Change Icon',
      'blocklist': 'Blocklist',
      'notification_sound': 'Notification Sound',
      'notification_vibration': 'Notification Vibration',
      'about_us': 'About Us',
      'delete_account': 'Delete account',
      'privacy_policy': 'Privacy Policy',
      'clean_cache': 'Clean Cache',
      'switch_accounts': 'Switch Accounts',
      'log_out': 'Log out',
      'for_you': 'For You',
      'follow': 'Follow',
      'game': 'Game',
      'messages': 'Messages',
      'me': 'Me',
    };

    final Map tamilMap = {
      'settings': 'அமைப்புகள்',
      'app_language': 'ஆப் மொழி',
      'change_icon': 'ஐகான் மாற்று',
      'blocklist': 'தடுக்கப்பட்டோர் பட்டியல்',
      'notification_sound': 'அறிவிப்பு ஒலி',
      'notification_vibration': 'அறிவிப்பு அதிர்வு',
      'about_us': 'எங்களைப் பற்றி',
      'delete_account': 'கணக்கை நீக்கு',
      'privacy_policy': 'தனியுரிமைக் கொள்கை',
      'clean_cache': 'கேச் சுத்தம் செய்',
      'switch_accounts': 'கணக்குகளை மாற்று',
      'log_out': 'வெளியேறு',
      'for_you': 'உங்களுக்காக',
      'follow': 'பின்தொடர்',
      'game': 'விளையாட்டு',
      'messages': 'செய்திகள்',
      'me': 'நான்',
    };

    final Map hindiMap = {
      'settings': 'सेटिंग्स',
      'app_language': 'ऐप भाषा',
      'change_icon': 'आइकन बदलें',
      'blocklist': 'ब्लॉकलिस्ट',
      'notification_sound': 'नोटिफिकेशन साउंड',
      'notification_vibration': 'नोटिफिकेशन वाइब्रेशन',
      'about_us': 'हमारे बारे में',
      'delete_account': 'अकाउंट हटाएं',
      'privacy_policy': 'गोपनीयता नीति',
      'clean_cache': 'कैश साफ़ करें',
      'switch_accounts': 'अकाउंट बदलें',
      'log_out': 'लॉग आउट',
      'for_you': 'आपके लिए',
      'follow': 'फॉलो',
      'game': 'गेम',
      'messages': 'मैसेज',
      'me': 'मैं',
    };

    if (isTamil && tamilMap.containsKey(key)) {
      return '${tamilMap[key]}';
    }
    if (isHindi && hindiMap.containsKey(key)) {
      return '${hindiMap[key]}';
    }
    if (englishMap.containsKey(key)) {
      return '${englishMap[key]}';
    }
    return key;
  }

  void setLanguage(String language) {
    selectedLanguage.value = language;
    _bump();
  }

  void setIconStyle(String styleName) {
    selectedIconStyle.value = styleName;
    _bump();
  }

  void setNotificationSound(bool enabled) {
    notificationSoundEnabled.value = enabled;
    if (enabled) {
      triggerAlertFeedback(playSound: true, vibrate: false);
    }
    _bump();
  }

  void setNotificationVibration(bool enabled) {
    notificationVibrationEnabled.value = enabled;
    if (enabled) {
      triggerAlertFeedback(playSound: false, vibrate: true);
    }
    _bump();
  }

  void triggerAlertFeedback({bool playSound = true, bool vibrate = true}) {
    if (playSound && notificationSoundEnabled.value) {
      SystemSound.play(SystemSoundType.click);
    }
    if (vibrate && notificationVibrationEnabled.value) {
      HapticFeedback.mediumImpact();
    }
  }

  bool isUserBlocked(String idOrName) {
    final target = idOrName.trim().toLowerCase();
    if (target.isEmpty) return false;
    for (var i = 0; i < blockedUsers.length; i++) {
      final entry = blockedUsers[i];
      final idVal = '${entry['id']}'.trim().toLowerCase();
      final nameVal = '${entry['name']}'.trim().toLowerCase();
      if (idVal == target || nameVal == target) {
        return true;
      }
    }
    return false;
  }

  void blockUser({
    required String id,
    required String name,
    String reason = 'Blocked by user',
  }) {
    if (name.trim().isEmpty && id.trim().isEmpty) return;
    if (!isUserBlocked(id.isNotEmpty ? id : name)) {
      blockedUsers.add({
        'id': id.isNotEmpty ? id : name,
        'name': name.isNotEmpty ? name : id,
        'reason': reason,
      });
      _bump();
    }
  }

  void unblockUserAt(int index) {
    if (index >= 0 && index < blockedUsers.length) {
      blockedUsers.removeAt(index);
      _bump();
    }
  }

  void _saveActiveAccountSnapshot() {
    final snapshot = {
      'userId': activeUserId,
      'name': activeUserName,
      'method': activeLoginMethod,
      'gender': activeGender,
      'likedIds': List.from(activeLikedIds),
      'favoriteIds': List.from(activeFavoriteIds),
    };

    accountBackupVault[activeUserId] = snapshot;

    int existingIndex = -1;
    for (var i = 0; i < savedAccounts.length; i++) {
      if ('${savedAccounts[i]['userId']}' == activeUserId) {
        existingIndex = i;
        break;
      }
    }

    if (existingIndex >= 0) {
      savedAccounts[existingIndex] = snapshot;
    } else {
      savedAccounts.add(snapshot);
    }
  }

  void registerOrLoginAccount({
    required String userId,
    required String name,
    required String method,
    String gender = 'Male',
  }) {
    final cleanId = userId.trim().isEmpty ? 'guest_001' : userId.trim();
    final cleanName = name.trim().isEmpty ? 'User' : name.trim();

    activeUserId = cleanId;
    activeUserName = cleanName;
    activeLoginMethod = method;
    activeGender = gender;

    if (accountBackupVault.containsKey(cleanId)) {
      final saved = accountBackupVault[cleanId];
      activeUserName = '${saved['name'] ?? cleanName}';
      activeLoginMethod = '${saved['method'] ?? method}';
      activeGender = '${saved['gender'] ?? gender}';
      activeLikedIds = saved['likedIds'] is List
          ? List.from(saved['likedIds'])
          : [];
      activeFavoriteIds = saved['favoriteIds'] is List
          ? List.from(saved['favoriteIds'])
          : [];
    } else {
      activeLikedIds = [];
      activeFavoriteIds = [];
    }

    _saveActiveAccountSnapshot();
    _bump();
  }

  void switchToAccountById(String userId) {
    _saveActiveAccountSnapshot();
    if (accountBackupVault.containsKey(userId)) {
      final target = accountBackupVault[userId];
      activeUserId = '${target['userId'] ?? userId}';
      activeUserName = '${target['name'] ?? 'User'}';
      activeLoginMethod = '${target['method'] ?? 'Account'}';
      activeGender = '${target['gender'] ?? 'Male'}';
      activeLikedIds = target['likedIds'] is List
          ? List.from(target['likedIds'])
          : [];
      activeFavoriteIds = target['favoriteIds'] is List
          ? List.from(target['favoriteIds'])
          : [];
      _bump();
    }
  }

  void toggleLike(String itemId) {
    if (activeLikedIds.contains(itemId)) {
      activeLikedIds.remove(itemId);
    } else {
      activeLikedIds.add(itemId);
    }
    _saveActiveAccountSnapshot();
    _bump();
  }

  void toggleFavorite(String itemId) {
    if (activeFavoriteIds.contains(itemId)) {
      activeFavoriteIds.remove(itemId);
    } else {
      activeFavoriteIds.add(itemId);
    }
    _saveActiveAccountSnapshot();
    _bump();
  }

  void cleanCacheKeepVault() {
    _saveActiveAccountSnapshot();
    cacheSizeLabel.value = '0.00 MB';
    selectedLanguage.value = 'English';
    _bump();
  }

  void restoreAccountFromVaultById(String userId) {
    final cleanId = userId.trim();
    if (cleanId.isEmpty) return;
    if (accountBackupVault.containsKey(cleanId)) {
      switchToAccountById(cleanId);
    } else {
      registerOrLoginAccount(
        userId: cleanId,
        name: 'Restored ($cleanId)',
        method: 'Restored ID',
        gender: 'Male',
      );
    }
  }

  void deleteCurrentAccountCompletely() {
    final idToRemove = activeUserId;
    accountBackupVault.remove(idToRemove);
    savedAccounts.removeWhere((acc) => '${acc['userId']}' == idToRemove);

    activeUserId = '';
    activeUserName = '';
    activeLoginMethod = '';
    activeGender = '';
    activeLikedIds = [];
    activeFavoriteIds = [];
    selectedLanguage.value = 'English';
    _bump();
  }

  void logoutSession() {
    _saveActiveAccountSnapshot();
    selectedLanguage.value = 'English';
    _bump();
  }
}
