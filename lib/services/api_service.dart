import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/calling_list_model.dart';
import '../models/user_model.dart';

class ApiService {
  final ApiClient _client;

  ApiService(this._client);

  void setAuthToken(String? token) {
    _client.setAuthToken(token);
  }

  /// Registers a new user account.
  Future<UserModel> registerUser({
    required String name,
    required String email,
    required String password,
    required String whatsappNumber,
    required String mobileNumber,
  }) async {
    if (ApiConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 700));
      return UserModel(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        phone: mobileNumber,
        whatsappNumber: whatsappNumber,
      );
    }

    final response = await _client.post(
      ApiConstants.register,
      data: {
        'username': name,
        'email': email,
        'password': password,
      },
    );

    final data = _asMap(response.data);
    if (data.containsKey('user') || data.containsKey('_id') || data.containsKey('id')) {
      return UserModel.fromJson(data);
    }
    return UserModel(
      id: '',
      name: name,
      email: email,
      phone: mobileNumber,
      whatsappNumber: whatsappNumber,
    );
  }

  /// Sends a 6-digit OTP to the user's email.
  Future<String> sendOtp({
    required String email,
    required String phoneNumber,
  }) async {
    if (ApiConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 500));
      return 'OTP sent';
    }

    final response = await _client.post(
      ApiConstants.sendOtp,
      data: {
        'email': email,
      },
    );

    final data = _asMap(response.data);
    return (data['message'] ?? 'OTP sent').toString();
  }

  /// Verifies the 6-digit OTP code.
  Future<bool> verifyOtp({
    required String email,
    required String phoneNumber,
    required String otp,
  }) async {
    if (ApiConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (otp.length != 6) {
        throw const ApiException('Please enter a valid 6-digit OTP.');
      }
      return true;
    }

    final response = await _client.post(
      ApiConstants.verifyOtp,
      data: {
        'email': email,
        'otp': otp,
      },
    );

    final data = _asMap(response.data);
    return data['verified'] == true ||
        data['success'] == true ||
        response.statusCode == 200;
  }

  /// Authenticates an existing user and returns their [UserModel] with token.
  Future<UserModel> loginUser({
    required String email,
    required String password,
  }) async {
    if (ApiConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 700));
      final derivedName = email.split('@').first;
      final formattedName = derivedName.isEmpty
          ? 'Swati'
          : derivedName[0].toUpperCase() + derivedName.substring(1);

      return UserModel(
        id: 'usr_101',
        name: formattedName,
        email: email,
        phone: '+919876543210',
        whatsappNumber: '+919876543210',
        token: 'mock_jwt_token_get_calley',
      );
    }

    final response = await _client.post(
      ApiConstants.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    final data = _asMap(response.data);
    final user = UserModel.fromJson(data);
    if (user.token != null) {
      _client.setAuthToken(user.token);
    }
    return user;
  }

  Future<String> forgotPassword({required String email}) async {
    if (ApiConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 500));
      return 'Password reset instructions sent to $email';
    }

    final response = await _client.post(
      ApiConstants.forgotPassword,
      data: {'email': email},
    );
    final data = _asMap(response.data);
    return (data['message'] ?? 'Password reset link sent').toString();
  }

  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (ApiConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 500));
      return 'Password updated successfully';
    }

    final response = await _client.post(
      ApiConstants.changePassword,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
    final data = _asMap(response.data);
    return (data['message'] ?? 'Password updated successfully').toString();
  }

  /// Fetches available calling lists for the logged-in user.
  Future<List<CallingListModel>> fetchCallingLists({String? userId}) async {
    if (ApiConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 600));
      return _mockCallingLists;
    }

    final response = await _client.get(
      ApiConstants.callingLists,
      queryParameters: userId != null ? {'userId': userId} : null,
    );

    final raw = response.data;
    final List<dynamic> listJson;
    if (raw is List) {
      listJson = raw;
    } else if (raw is Map<String, dynamic>) {
      if (raw['lists'] is List) {
        listJson = raw['lists'] as List<dynamic>;
      } else if (raw['data'] is List) {
        listJson = raw['data'] as List<dynamic>;
      } else if (raw.containsKey('_id') || raw.containsKey('id')) {
        // Postman Get List returns a single list object: {"_id": "...", "name": "Test List", ...}
        listJson = [raw];
      } else {
        listJson = const [];
      }
    } else {
      listJson = const [];
    }

    return listJson
        .whereType<Map<String, dynamic>>()
        .map(CallingListModel.fromJson)
        .toList();
  }

  /// Fetches detailed statistics and contacts for a specific calling list.
  Future<CallingListModel> fetchCallingListDetails(
    String listId, {
    String? listName,
  }) async {
    if (ApiConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 500));
      return _mockCallingLists.firstWhere(
        (item) => item.id == listId,
        orElse: () => _mockCallingLists.first,
      );
    }

    final response = await _client.get(ApiConstants.listDetails(listId));
    final data = _asMap(response.data);
    final parsed = CallingListModel.fromJson(data);
    return CallingListModel(
      id: parsed.id.isNotEmpty ? parsed.id : listId,
      name: (listName != null && listName.isNotEmpty) ? listName : parsed.name,
      totalCalls: parsed.totalCalls,
      pendingCount: parsed.pendingCount,
      doneCount: parsed.doneCount,
      scheduleCount: parsed.scheduleCount,
      contacts: parsed.contacts,
    );
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    return <String, dynamic>{};
  }

  static final List<CallingListModel> _mockCallingLists = [
    CallingListModel(
      id: '68626fb697757cb741f449b9',
      name: 'Test List',
      totalCalls: 61,
      pendingCount: 27,
      doneCount: 23,
      scheduleCount: 11,
      contacts: [
        const CallContactModel(
          id: 'c_1',
          name: 'Aarav Sharma',
          phoneNumber: '+919876543210',
          status: CallStatus.pending,
        ),
        const CallContactModel(
          id: 'c_2',
          name: 'Priya Nair',
          phoneNumber: '+919822334455',
          status: CallStatus.pending,
        ),
        const CallContactModel(
          id: 'c_3',
          name: 'Rohan Verma',
          phoneNumber: '+919811223344',
          status: CallStatus.done,
          notes: 'Interested in demo next week',
        ),
        const CallContactModel(
          id: 'c_4',
          name: 'Sneha Patel',
          phoneNumber: '+919900112233',
          status: CallStatus.scheduled,
          scheduledTime: 'Today, 4:30 PM',
        ),
        const CallContactModel(
          id: 'c_5',
          name: 'Vikram Singh',
          phoneNumber: '+919765432109',
          status: CallStatus.done,
          notes: 'Follow-up brochure sent',
        ),
      ],
    ),
    const CallingListModel(
      id: 'list_leads_2',
      name: 'Inbound Leads - Dec',
      totalCalls: 35,
      pendingCount: 15,
      doneCount: 14,
      scheduleCount: 6,
      contacts: [
        CallContactModel(
          id: 'c_6',
          name: 'Ananya Gupta',
          phoneNumber: '+919845012345',
          status: CallStatus.pending,
        ),
        CallContactModel(
          id: 'c_7',
          name: 'Karan Mehta',
          phoneNumber: '+919833445566',
          status: CallStatus.scheduled,
          scheduledTime: 'Tomorrow, 11:00 AM',
        ),
      ],
    ),
  ];
}
