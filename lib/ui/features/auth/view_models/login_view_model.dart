import 'package:flutter/foundation.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';

/// ViewModel managing authentication form submission state.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required AuthRepository authRepository})
      : _authRepository = authRepository;

  final AuthRepository _authRepository;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  bool _obscurePassword = true;
  bool get obscurePassword => _obscurePassword;

  AppException? _error;
  AppException? get error => _error;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      await _authRepository.login(
        username: username.trim(),
        password: password,
      );
      return true;
    } on AppException catch (error) {
      if (kDebugMode) {
        debugPrint('Login AppException (${error.runtimeType}): ${error.message}');
      }
      _error = error;
      return false;
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('Login unexpected error: $error\n$stackTrace');
      }
      _error = UnknownAppException(message: error.toString());
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
