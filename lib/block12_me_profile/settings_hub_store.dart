import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_verification_store.dart';

class SettingsHubStore {
  SettingsHubStore._() {
    _hydrateFromDisk();
  }

  static final SettingsHubStore instance = SettingsHubStore._();

  static const String _prefsVaultKey = 'fizz_account_vault_v1';
  static const String _prefsBurnedIdsKey = 'fizz_burned_ids_v1';
  static const String _prefsNextIdKey = 'fizz_next_6digit_id_v1';
  static const String _prefsActiveIdKey = 'fizz_active_user_id_v1';
  static const int _startingSixDigitId = 800001;

  final SettingsVerificationStore _verificationStore =
      SettingsVerificationStore.instance;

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

  int _nextSixDigitCounter = _startingSixDigitId;
  final Set<String> _burnedIds = <String>{};
  final Map<String, String> _loginKeyToSixDigitId = <String, String>{};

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
  final List savedAccounts = [];

  // Backup vault keyed by 6-digit userId
  final Map accountBackupVault = {};

  String activeUserId = '';
  String activeUserName = 'Guest';
  String activeLoginMethod = 'Guest';
  String activeGender = 'Female';
  String activeCountry = 'India';
  String activeDob = '10/10/2000';
  List activeLikedIds = [];
  List activeFavoriteIds = [];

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

  List> get pendingFemaleVerifications =>
      _verificationStore.pendingFemaleVerifications;

  void _bump() {
    stateRevision.value = stateRevision.value + 1;
  }

  bool _isValidSixDigitId(String raw) {
    final trimmed = raw.trim();
    return RegExp(r'^[0-9]{6}$').hasMatch(trimmed);
  }

  String allocateNextSixDigitId() {
    while (_burnedIds.contains('$_nextSixDigitCounter') ||
        accountBackupVault.containsKey('$_nextSixDigitCounter')) {
      _nextSixDigitCounter++;
    }
    final allocated = '$_nextSixDigitCounter';
    _nextSixDigitCounter++;
    return allocated;
  }

  int calculateAgeFromDob(String dobString) {
    final clean = dobString.trim().split(' ').first;
    DateTime? parsed;
    final slashParts = clean.split('/');
    final dashParts = clean.split('-');

    if (slashParts.length == 3) {
      final d = int.tryParse(slashParts[0]);
      final m = int.tryParse(slashParts[1]);
      final y = int.tryParse(slashParts[2]);
      if (d != null && m != null && y != null && y > 1900) {
        parsed = DateTime(y, m, d);
      }
    } else if (dashParts.length == 3) {
      final y = int.tryParse(dashParts[0]);
      final m = int.tryParse(dashParts[1]);
      final d = int.tryParse(dashParts[2]);
      if (d != null && m != null && y != null && y > 1900) {
        parsed = DateTime(y, m, d);
      }
    }

    if (parsed == null) return 24;
    final now = DateTime.now();
    int age = now.year - parsed.year;
    if (now.month < parsed.month ||
        (now.month == parsed.month && now.day < parsed.day)) {
      age--;
    }
    return age < 18 ? 18 : age;
  }

  int get activeAge => calculateAgeFromDob(activeDob);

  String get activeRole =>
      activeGender.toLowerCase() == 'female' ? 'Streamer' : 'User';

  String get activeGenderSymbol =>
      activeGender.toLowerCase() == 'female' ? '♀' : '♂';

  bool isVerificationRejected(String identifierOrId) {
    return _verificationStore.isVerificationRejected(identifierOrId, _burnedIds);
  }

  String submitFemaleVerificationForAdminReview({
    required String identifier,
    required String userName,
    required String country,
    required String dob,
    required int confidenceScore,
    required List<String> capturedSteps,
    required String photoTag,
  }) {
    final requestId = _verificationStore.submitFemaleVerification(
      identifier: identifier,
      userName: userName,
      country: country,
      dob: dob,
      confidenceScore: confidenceScore,
      capturedSteps: capturedSteps,
      photoTag: photoTag,
    );
    _persistToDisk();
    _bump();
    return requestId;
  }

  void approveFemaleVerification(String requestId) {
    final req = _verificationStore.removePendingByRequestId(requestId);
    if (req == null) return;

    final identifier = '${req['identifier'] ?? ''}';
    final userName = '${req['userName'] ?? 'Verified Streamer'}';
    final country = '${req['country'] ?? 'India'}';
    final dob = '${req['dob'] ?? '10/10/2000'}';

    _verificationStore.clearRejectedKey(identifier);
    registerOrLoginAccount(
      userId: identifier,
      name: userName,
      method: 'Admin Approved Female',
      gender: 'Female',
      country: country,
      dob: dob,
    );

    _persistToDisk();
    _bump();
  }
  void rejectFemaleVerification(String requestId) {
    final req = _verificationStore.removePendingByRequestId(requestId);
    if (req == null) return;

    final identifier = '${req['identifier'] ?? ''}'.trim().toLowerCase();
    if (identifier.isNotEmpty) {
      _verificationStore.markRejectedKey(identifier);
      final mappedId = _loginKeyToSixDigitId[identifier];
      if (mappedId != null && mappedId.isNotEmpty) {
        _burnedIds.add(mappedId);
        accountBackupVault.remove(mappedId);
        savedAccounts.removeWhere((acc) => '${acc['userId']}' == mappedId);
      }
    }

    _persistToDisk();
    _bump();
  }

  Future<void> _hydrateFromDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedNext = prefs.getInt(_prefsNextIdKey);
      if (savedNext != null && savedNext >= _startingSixDigitId) {
        _nextSixDigitCounter = savedNext;
      }

      final burnedList = prefs.getStringList(_prefsBurnedIdsKey) ?? <String>[];
      _burnedIds.addAll(burnedList);

      await _verificationStore.loadFromPrefs(prefs);

      final rawVault = prefs.getString(_prefsVaultKey);
      if (rawVault != null && rawVault.isNotEmpty) {
        final decoded = jsonDecode(rawVault);
        if (decoded is Map) {
          accountBackupVault.clear();
          savedAccounts.clear();
          _loginKeyToSixDigitId.clear();

          decoded.forEach((key, value) {
            final k = '$key';
            if (value is Map && !_burnedIds.contains(k)) {
              final entry = Map<String, dynamic>.from(value);
              accountBackupVault[k] = entry;
              savedAccounts.add(entry);
              final loginKey = '${entry['loginKey'] ?? ''}';
              if (loginKey.isNotEmpty) {
                _loginKeyToSixDigitId[loginKey] = k;
              }
            }
          });
        }
      }
      final storedActiveId = prefs.getString(_prefsActiveIdKey) ?? '';
      if (storedActiveId.isNotEmpty &&
          accountBackupVault.containsKey(storedActiveId) &&
          !_burnedIds.contains(storedActiveId)) {
        final target = accountBackupVault[storedActiveId];
        activeUserId = '${target['userId'] ?? storedActiveId}';
        activeUserName = '${target['name'] ?? 'User'}';
        activeLoginMethod = '${target['method'] ?? 'Account'}';
        activeGender = '${target['gender'] ?? 'Female'}';
        activeCountry = '${target['country'] ?? 'India'}';
        activeDob = '${target['dob'] ?? '10/10/2000'}';
        activeLikedIds =
            target['likedIds'] is List ? List.from(target['likedIds']) : [];
        activeFavoriteIds = target['favoriteIds'] is List
            ? List.from(target['favoriteIds'])
            : [];
      }
      _bump();
    } catch (_) {}
  }

  Future<void> _persistToDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefsNextIdKey, _nextSixDigitCounter);
      await prefs.setStringList(_prefsBurnedIdsKey, _burnedIds.toList());
      await _verificationStore.saveToPrefs(prefs);
      await prefs.setString(_prefsVaultKey, jsonEncode(accountBackupVault));
      await prefs.setString(_prefsActiveIdKey, activeUserId);
    } catch (_) {}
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

  void _saveActiveAccountSnapshot({String? loginKey}) {
    if (!_isValidSixDigitId(activeUserId) || _burnedIds.contains(activeUserId)) {
      return;
    }

    final existing = accountBackupVault[activeUserId];
    final effectiveLoginKey = (loginKey != null && loginKey.trim().isNotEmpty)
        ? loginKey.trim().toLowerCase()
        : (existing is Map ? '${existing['loginKey'] ?? ''}' : '');

    if (effectiveLoginKey.isNotEmpty) {
      _loginKeyToSixDigitId[effectiveLoginKey] = activeUserId;
    }

    final snapshot = {
      'userId': activeUserId,
      'loginKey': effectiveLoginKey,
      'name': activeUserName,
      'method': activeLoginMethod,
      'gender': activeGender,
      'role': activeRole,
      'country': activeCountry,
      'dob': activeDob,
      'age': activeAge,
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
    _persistToDisk();
  }

  String registerOrLoginAccount({
    required String userId,
    required String name,
    required String method,
    String gender = 'Female',
    String country = 'India',
    String dob = '10/10/2000',
  }) {
    final rawKey = userId.trim().toLowerCase();
    final cleanName = name.trim().isEmpty ? 'User' : name.trim();

    String resolvedSixDigitId = '';

    if (_isValidSixDigitId(rawKey) && !_burnedIds.contains(rawKey)) {
      resolvedSixDigitId = rawKey;
    } else if (rawKey.isNotEmpty && _loginKeyToSixDigitId.containsKey(rawKey)) {
      final mapped = _loginKeyToSixDigitId[rawKey]!;
      if (!_burnedIds.contains(mapped) &&
          accountBackupVault.containsKey(mapped)) {
        resolvedSixDigitId = mapped;
      }
    }

    if (resolvedSixDigitId.isEmpty) {
      resolvedSixDigitId = allocateNextSixDigitId();
    }

    activeUserId = resolvedSixDigitId;
    activeUserName = cleanName;
    activeLoginMethod = method;
    activeGender = gender;
    activeCountry = country;
    activeDob = dob;
    if (accountBackupVault.containsKey(resolvedSixDigitId)) {
      final saved = accountBackupVault[resolvedSixDigitId];
      activeUserName = '${saved['name'] ?? cleanName}';
      activeLoginMethod = '${saved['method'] ?? method}';
      activeGender = '${saved['gender'] ?? gender}';
      activeCountry = '${saved['country'] ?? country}';
      activeDob = '${saved['dob'] ?? dob}';
      activeLikedIds =
          saved['likedIds'] is List ? List.from(saved['likedIds']) : [];
      activeFavoriteIds =
          saved['favoriteIds'] is List ? List.from(saved['favoriteIds']) : [];
    } else {
      activeLikedIds = [];
      activeFavoriteIds = [];
    }

    _saveActiveAccountSnapshot(loginKey: rawKey);
    _bump();
    return resolvedSixDigitId;
  }
  void updateActiveProfileDetails({
    String? name,
    String? gender,
    String? country,
    String? dob,
  }) {
    if (activeUserId.isEmpty || !_isValidSixDigitId(activeUserId)) {
      activeUserId = allocateNextSixDigitId();
    }
    if (name != null && name.trim().isNotEmpty) {
      activeUserName = name.trim();
    }
    if (gender != null && gender.trim().isNotEmpty) {
      activeGender = gender.trim();
    }
    if (country != null && country.trim().isNotEmpty) {
      activeCountry = country.trim();
    }
    if (dob != null && dob.trim().isNotEmpty) {
      activeDob = dob.trim();
    }
    _saveActiveAccountSnapshot();
    _bump();
  }

  void switchToAccountById(String userId) {
    _saveActiveAccountSnapshot();
    if (_burnedIds.contains(userId)) return;
    if (accountBackupVault.containsKey(userId)) {
      final target = accountBackupVault[userId];
      activeUserId = '${target['userId'] ?? userId}';
      activeUserName = '${target['name'] ?? 'User'}';
      activeLoginMethod = '${target['method'] ?? 'Account'}';
      activeGender = '${target['gender'] ?? 'Female'}';
      activeCountry = '${target['country'] ?? 'India'}';
      activeDob = '${target['dob'] ?? '10/10/2000'}';
      activeLikedIds =
          target['likedIds'] is List ? List.from(target['likedIds']) : [];
      activeFavoriteIds =
          target['favoriteIds'] is List ? List.from(target['favoriteIds']) : [];
      _persistToDisk();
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
    if (cleanId.isEmpty || _burnedIds.contains(cleanId)) return;
    if (accountBackupVault.containsKey(cleanId)) {
      switchToAccountById(cleanId);
    } else if (_isValidSixDigitId(cleanId)) {
      registerOrLoginAccount(
        userId: cleanId,
        name: 'Restored ($cleanId)',
        method: 'Restored ID',
        gender: 'Female',
      );
    }
  }

  void deleteCurrentAccountCompletely() {
    final idToRemove = activeUserId.trim();
    if (idToRemove.isNotEmpty) {
      _burnedIds.add(idToRemove);
      final removedEntry = accountBackupVault.remove(idToRemove);
      if (removedEntry is Map) {
        final lk = '${removedEntry['loginKey'] ?? ''}';
        if (lk.isNotEmpty) {
          _loginKeyToSixDigitId.remove(lk);
        }
      }
      _loginKeyToSixDigitId.removeWhere((_, val) => val == idToRemove);
      savedAccounts.removeWhere((acc) => '${acc['userId']}' == idToRemove);
    }

    activeUserId = '';
    activeUserName = '';
    activeLoginMethod = '';
    activeGender = '';
    activeCountry = 'India';
    activeDob = '10/10/2000';
    activeLikedIds = [];
    activeFavoriteIds = [];
    selectedLanguage.value = 'English';
    _persistToDisk();
    _bump();
  }

  void logoutSession() {
    _saveActiveAccountSnapshot();
    selectedLanguage.value = 'English';
    _bump();
  }
}
