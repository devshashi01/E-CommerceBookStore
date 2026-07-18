import 'package:flutter/material.dart';
import '../models/user.dart';

class UserProvider extends InheritedNotifier<UserNotifier> {
  const UserProvider({
    super.key,
    required UserNotifier notifier,
    required super.child,
  }) : super(notifier: notifier);

  static UserNotifier of(BuildContext context) {
    final p = context.dependOnInheritedWidgetOfExactType<UserProvider>();
    assert(p != null, 'No UserProvider found in widget tree');
    return p!.notifier!;
  }
}

class UserNotifier extends ChangeNotifier {
  AppUser? _user;
  bool _isGuest = false;

  AppUser? get user => _user;
  bool get isGuest => _isGuest;
  bool get isLoggedIn => _user != null || _isGuest;

  void loginAsGuest() {
    _isGuest = true;
    _user = null;
    notifyListeners();
  }

  void login(AppUser user) {
    _user = user;
    _isGuest = false;
    notifyListeners();
  }

  void updateProfile(AppUser updated) {
    _user = updated;
    notifyListeners();
  }

  void logout() {
    _user = null;
    _isGuest = false;
    notifyListeners();
  }
}
