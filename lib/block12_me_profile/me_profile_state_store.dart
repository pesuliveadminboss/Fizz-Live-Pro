import 'package:flutter/foundation.dart';

class MeProfileStateStore extends ChangeNotifier {
  MeProfileStateStore._();

  static final MeProfileStateStore instance = MeProfileStateStore._();

  String userName = 'mystery too....';
  String userId = '211951137';
  String regionText = 'Tamil Nadu';
  int level = 10;
  int iLikeCount = 957;
  int likeMeCount = 47;
  int gemsBalance = 1670;
  int beansBalance = 0;
  String selectedFrameName = 'None';
  String customPhotoLabel = '';
  bool hasMonthlyCard = false;
  bool isSignedInToday = false;
  bool isLoggedIn = true;

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  void _notifyAll() {
    revision.value++;
    notifyListeners();
  }

  void updateProfileInfo({
    String? name,
    String? id,
    String? region,
    int? userLevel,
  }) {
    if (name != null && name.trim().isNotEmpty) {
      userName = name.trim();
    }
    if (id != null && id.trim().isNotEmpty) {
      userId = id.trim();
    }
    if (region != null && region.trim().isNotEmpty) {
      regionText = region.trim();
    }
    if (userLevel != null && userLevel > 0) {
      level = userLevel;
    }
    _notifyAll();
  }

  void setAvatarPhoto(String label) {
    customPhotoLabel = label;
    _notifyAll();
  }

  void setAvatarFrame(String frameName) {
    selectedFrameName = frameName;
    _notifyAll();
  }

  void addGems(int amount) {
    if (amount <= 0) return;
    gemsBalance += amount;
    _notifyAll();
  }

  void convertIncomeToBeans(int beansAmount) {
    if (beansAmount <= 0) return;
    beansBalance += beansAmount;
    _notifyAll();
  }

  void activateMonthlyCard({int bonusGems = 500}) {
    hasMonthlyCard = true;
    gemsBalance += bonusGems;
    _notifyAll();
  }

  void claimDailySignIn({int rewardGems = 50}) {
    if (!isSignedInToday) {
      isSignedInToday = true;
      gemsBalance += rewardGems;
      _notifyAll();
    }
  }

  void logout() {
    isLoggedIn = false;
    _notifyAll();
  }

  void loginAgain() {
    isLoggedIn = true;
    _notifyAll();
  }
}
