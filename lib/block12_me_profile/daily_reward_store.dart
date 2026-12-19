import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DailyRewardStore {
  DailyRewardStore._() {
    hydrate();
  }

  static final DailyRewardStore instance = DailyRewardStore._();

  static const String _prefsKey = 'fizz_daily_reward_sync_v1';

  final ValueNotifier revision = ValueNotifier(0);

  String _dayStamp = '';
  final Set _giftedFemaleKeys = {};
  int privateCallsCompleted = 0;
  int chatRoomSecondsAccumulated = 0;

  bool giftTaskClaimed = false;
  bool privateCallTaskClaimed = false;
  bool chatRoomTaskClaimed = false;

  int get uniqueGiftGirlsCount => _giftedFemaleKeys.length > 3
      ? 3
      : _giftedFemaleKeys.length;

  int get chatRoomMinutesCompleted {
    final mins = chatRoomSecondsAccumulated ~/ 60;
    return mins > 5 ? 5 : mins;
  }

  bool get isGiftTaskReady => uniqueGiftGirlsCount >= 3;
  bool get isPrivateCallTaskReady => privateCallsCompleted >= 1;
  bool get isChatRoomTaskReady => chatRoomMinutesCompleted >= 5;

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  void _ensureToday() {
    final today = _todayKey();
    if (_dayStamp != today) {
      _dayStamp = today;
      _giftedFemaleKeys.clear();
      privateCallsCompleted = 0;
      chatRoomSecondsAccumulated = 0;
      giftTaskClaimed = false;
      privateCallTaskClaimed = false;
      chatRoomTaskClaimed = false;
    }
  }

  void _bump() {
    revision.value = (revision.value as int) + 1;
  }

  Future hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      _ensureToday();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map && decoded['date'] == _todayKey()) {
          _dayStamp = '${decoded['date']}';
          _giftedFemaleKeys.clear();
          final recipients = decoded['giftedRecipients'];
          if (recipients is List) {
            for (var i = 0; i < recipients.length; i++) {
              final k = '${recipients[i]}'.trim().toLowerCase();
              if (k.isNotEmpty) _giftedFemaleKeys.add(k);
            }
          }
          privateCallsCompleted = decoded['privateCallsCompleted'] is int
              ? decoded['privateCallsCompleted'] as int
              : 0;
          chatRoomSecondsAccumulated =
              decoded['chatRoomSecondsAccumulated'] is int
                  ? decoded['chatRoomSecondsAccumulated'] as int
                  : 0;
          giftTaskClaimed = decoded['giftTaskClaimed'] == true;
          privateCallTaskClaimed = decoded['privateCallTaskClaimed'] == true;
          chatRoomTaskClaimed = decoded['chatRoomTaskClaimed'] == true;
        }
      }
      _bump();
    } catch (_) {}
  }

  Future _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = [];
      for (final item in _giftedFemaleKeys) {
        list.add('$item');
      }
      await prefs.setString(
        _prefsKey,
        jsonEncode({
          'date': _todayKey(),
          'giftedRecipients': list,
          'privateCallsCompleted': privateCallsCompleted,
          'chatRoomSecondsAccumulated': chatRoomSecondsAccumulated,
          'giftTaskClaimed': giftTaskClaimed,
          'privateCallTaskClaimed': privateCallTaskClaimed,
          'chatRoomTaskClaimed': chatRoomTaskClaimed,
        }),
      );
    } catch (_) {}
  }

  // Call from Live Room when a wish gift is sent to a girl
  Future recordWishGiftSent({
    required String recipientId,
    required bool inLiveRoom,
  }) async {
    _ensureToday();
    if (!inLiveRoom) return;
    final cleanId = recipientId.trim().toLowerCase();
    if (cleanId.isEmpty) return;

    if (!_giftedFemaleKeys.contains(cleanId) && _giftedFemaleKeys.length < 3) {
      _giftedFemaleKeys.add(cleanId);
      await _persist();
      _bump();
    }
  }

  // Call when a private call with a girl completes
  Future recordPrivateCallCompleted() async {
    _ensureToday();
    if (privateCallsCompleted < 1) {
      privateCallsCompleted = 1;
      await _persist();
      _bump();
    }
  }

  // Call periodically or on exit from chat room with elapsed seconds
  Future addChatRoomSeconds(int seconds) async {
    _ensureToday();
    if (seconds <= 0) return;
    final maxSeconds = 5 * 60;
    if (chatRoomSecondsAccumulated < maxSeconds) {
      final next = chatRoomSecondsAccumulated + seconds;
      chatRoomSecondsAccumulated = next > maxSeconds ? maxSeconds : next;
      await _persist();
      _bump();
    }
  }

  Future markClaimed(String taskId) async {
    _ensureToday();
    if (taskId == 'wish_gifts_3') giftTaskClaimed = true;
    if (taskId == 'private_call_1') privateCallTaskClaimed = true;
    if (taskId == 'stay_chat_5m') chatRoomTaskClaimed = true;
    await _persist();
    _bump();
  }
}
