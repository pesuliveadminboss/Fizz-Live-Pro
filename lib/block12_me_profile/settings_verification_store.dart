import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsVerificationStore {
  SettingsVerificationStore._();

  static final SettingsVerificationStore instance = SettingsVerificationStore._();

  static const String _prefsPendingVerificationsKey =
      'fizz_pending_female_verifications_v1';
  static const String _prefsRejectedVerificationsKey =
      'fizz_rejected_female_verifications_v1';

  final List> pendingFemaleVerifications =
      >[];

  final Set<String> _rejectedVerificationKeys = <String>{};

  Future<void> loadFromPrefs(SharedPreferences prefs) async {
    try {
      final rejectedList =
          prefs.getStringList(_prefsRejectedVerificationsKey) ?? <String>[];
      _rejectedVerificationKeys
        ..clear()
        ..addAll(rejectedList);

      final rawPending = prefs.getString(_prefsPendingVerificationsKey);
      pendingFemaleVerifications.clear();
      if (rawPending != null && rawPending.isNotEmpty) {
        final decodedPending = jsonDecode(rawPending);
        if (decodedPending is List) {
          for (final item in decodedPending) {
            if (item is Map) {
              pendingFemaleVerifications.add(Map<String, dynamic>.from(item));
            }
          }
        }
      }
    } catch (_) {}
  }

  Future<void> saveToPrefs(SharedPreferences prefs) async {
    try {
      await prefs.setString(
        _prefsPendingVerificationsKey,
        jsonEncode(pendingFemaleVerifications),
      );
      await prefs.setStringList(
        _prefsRejectedVerificationsKey,
        _rejectedVerificationKeys.toList(),
      );
    } catch (_) {}
  }

  bool isVerificationRejected(String identifierOrId, Set<String> burnedIds) {
    final clean = identifierOrId.trim().toLowerCase();
    if (clean.isEmpty) return false;
    return _rejectedVerificationKeys.contains(clean) ||
        burnedIds.contains(clean);
  }

  String submitFemaleVerification({
    required String identifier,
    required String userName,
    required String country,
    required String dob,
    required int confidenceScore,
    required List<String> capturedSteps,
    required String photoTag,
  }) {
    final cleanIdentifier = identifier.trim().toLowerCase();
    final requestId = 'FV_${DateTime.now().millisecondsSinceEpoch}';

    pendingFemaleVerifications.removeWhere(
      (item) =>
          '${item['identifier'] ?? ''}'.trim().toLowerCase() == cleanIdentifier,
    );

    pendingFemaleVerifications.insert(0, {
      'requestId': requestId,
      'identifier': identifier.trim(),
      'userName': userName.trim().isEmpty ? 'Female Host' : userName.trim(),
      'country': country.trim().isEmpty ? 'India' : country.trim(),
      'dob': dob.trim().isEmpty ? '10/10/2000' : dob.trim(),
      'confidenceScore': confidenceScore,
      'stepsCompleted': capturedSteps,
      'photoTag': photoTag,
      'status': 'pending',
      'submittedAt': DateTime.now().toIso8601String(),
    });

    return requestId;
  }

  Map<String, dynamic>? removePendingByRequestId(String requestId) {
    final idx = pendingFemaleVerifications
        .indexWhere((item) => '${item['requestId']}' == requestId);
    if (idx < 0) return null;
    return Map<String, dynamic>.from(pendingFemaleVerifications.removeAt(idx));
  }

  void markRejectedKey(String identifier) {
    final clean = identifier.trim().toLowerCase();
    if (clean.isNotEmpty) {
      _rejectedVerificationKeys.add(clean);
    }
  }

  void clearRejectedKey(String identifier) {
    final clean = identifier.trim().toLowerCase();
    if (clean.isNotEmpty) {
      _rejectedVerificationKeys.remove(clean);
    }
  }
}
