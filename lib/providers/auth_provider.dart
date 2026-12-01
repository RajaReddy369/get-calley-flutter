import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;

  UserModel? _currentUser;
  LanguageOption _selectedLanguage = LanguageOption.supportedLanguages.first;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService {
    _hydrateFromStorage();
  }

  UserModel? get currentUser => _currentUser;
  LanguageOption get selectedLanguage => _selectedLanguage;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get hasSelectedLanguage => _storageService.hasSelectedLanguage;

  void _hydrateFromStorage() {
    final savedCode = _storageService.getSelectedLanguageCode();
    if (savedCode != null) {
      _selectedLanguage = LanguageOption.supportedLanguages.firstWhere(
        (lang) => lang.code == savedCode,
        orElse: () => LanguageOption.supportedLanguages.first,
      );
    }

    _currentUser = _storageService.getSavedUser();
    final token = _storageService.getAuthToken();
    if (token != null) {
      _apiService.setAuthToken(token);
    }
  }

  Future<void> selectLanguage(LanguageOption language) async {
    _selectedLanguage = language;
    await _storageService.saveLanguage(language);
    notifyListeners();
  }

  Future<bool> registerAndSendOtp({
    required String name,
    required String email,
    required String password,
    required String whatsappNumber,
    required String mobileNumber,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _apiService.registerUser(
        name: name,
        email: email,
        password: password,
        whatsappNumber: whatsappNumber,
        mobileNumber: mobileNumber,
      );
      await _apiService.sendOtp(
        email: email,
        phoneNumber: mobileNumber,
      );
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Registration failed. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> resendOtp({
    required String email,
    required String phoneNumber,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _apiService.sendOtp(email: email, phoneNumber: phoneNumber);
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Unable to resend OTP.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> verifyOtp({
    required String email,
    required String phoneNumber,
    required String otp,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final verified = await _apiService.verifyOtp(
        email: email,
        phoneNumber: phoneNumber,
        otp: otp,
      );
      if (!verified) {
        _errorMessage = 'Invalid OTP code. Please try again.';
      }
      _setLoading(false);
      return verified;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'OTP verification failed.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final user = await _apiService.loginUser(
        email: email,
        password: password,
      );
      _currentUser = user;
      await _storageService.saveUser(user);
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Sign in failed. Please check your credentials.';
      _setLoading(false);
      return false;
    }
  }

  Future<String?> forgotPassword({required String email}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final msg = await _apiService.forgotPassword(email: email);
      _setLoading(false);
      return msg;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return null;
    } catch (_) {
      _errorMessage = 'Could not process password reset.';
      _setLoading(false);
      return null;
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final msg = await _apiService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _setLoading(false);
      return msg;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return null;
    } catch (_) {
      _errorMessage = 'Unable to change password.';
      _setLoading(false);
      return null;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _apiService.setAuthToken(null);
    await _storageService.clearUserSession();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
