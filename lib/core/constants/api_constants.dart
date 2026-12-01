/// Centralized REST API configuration.
///
/// Replace [baseUrl] and endpoint paths with your exact Postman collection
/// values, then set [useMockApi] to `false` to hit the live backend.
class ApiConstants {
  ApiConstants._();

  /// Toggle to `false` once you configure your live backend [baseUrl] and endpoints.
  static const bool useMockApi = true;

  /// Base URL of the Get Calley REST API
  static const String baseUrl = 'https://mock-api.calleyacd.com/api';

  // Auth & OTP Endpoints
  static const String register = '/auth/register';
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String login = '/auth/login';
  static const String forgotPassword = '/auth/forgot-password';
  static const String changePassword = '/auth/change-password';

  // Calling Lists & Dashboard Analytics Endpoints
  static const String callingLists = '/list';
  static String listDetails(String listId) => '/list/$listId';
  static String listStats(String listId) => '/list/$listId/stats';
  static String listContacts(String listId) => '/list/$listId/contacts';
}
