import 'package:flutter/foundation.dart';

import '../models/sorta_models.dart';

class AuthViewModel extends ChangeNotifier {
  bool _isRegistering = false;
  AccountType _accountType = AccountType.member;

  bool get isRegistering => _isRegistering;
  AccountType get accountType => _accountType;

  void toggleRegistration() {
    _isRegistering = !_isRegistering;
    notifyListeners();
  }

  void selectAccountType(AccountType type) {
    _accountType = type;
    notifyListeners();
  }

  String resolveDisplayName({
    required String fullName,
    required String email,
    required String agencyName,
  }) {
    if (_accountType == AccountType.recycler && agencyName.trim().isNotEmpty) {
      return agencyName.trim();
    }
    if (fullName.trim().isNotEmpty) return fullName.trim();
    return email.split('@').first;
  }
}
