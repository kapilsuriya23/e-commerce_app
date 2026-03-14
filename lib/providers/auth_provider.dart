import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;

  UserModel? get user => _user;
  bool get isSignedIn => _user != null;

  /// Call this after a successful login / register.
  void signIn(UserModel user) {
    _user = user;
    notifyListeners();
  }

  /// Convenience sign-in with just name + email (no backend needed for now).
  void signInWithDetails({required String name, required String email}) {
    _user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
    );
    notifyListeners();
  }

  void signOut() {
    _user = null;
    notifyListeners();
  }
}
