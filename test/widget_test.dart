import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_calley/main.dart';
import 'package:get_calley/providers/auth_provider.dart';
import 'package:get_calley/providers/dashboard_provider.dart';
import 'package:get_calley/services/api_service.dart';
import 'package:get_calley/services/storage_service.dart';
import 'package:get_calley/core/network/api_client.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App launches to LanguageScreen on first run', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await StorageService.init();
    final apiService = ApiService(ApiClient());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(
              apiService: apiService,
              storageService: storageService,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => DashboardProvider(apiService: apiService),
          ),
        ],
        child: const GetCalleyApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Choose Your Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Select'), findsOneWidget);
  });
}
