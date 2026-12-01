# Get Calley - Automatic Call Dialer (Flutter)

A production-structured Flutter mobile application replicating the **Get Calley - Automatic Call Dialer** UI, navigation flow, analytics dashboard, and REST API integration.

## Folder Structure

```text
lib/
├── core/
│   ├── constants/
│   │   ├── api_constants.dart      # Base URL, endpoints, & mock/live toggle
│   │   ├── app_colors.dart         # Brand color palette
│   │   └── app_constants.dart      # App strings, URLs, & supported languages
│   ├── network/
│   │   └── api_client.dart         # Dio client with auth interceptor & error mapping
│   ├── theme/
│   │   └── app_theme.dart          # Material 3 theme & Google Fonts (Inter/Poppins)
│   └── utils/
│       └── app_utils.dart          # Snackbars, url_launcher, & phone dialer helpers
├── models/
│   ├── calling_list_model.dart     # CallingListModel, CallContactModel, CallStatus
│   └── user_model.dart             # UserModel with JSON serialization
├── providers/
│   ├── auth_provider.dart          # Language, Auth, OTP, & session state
│   └── dashboard_provider.dart     # Calling lists, active list stats, & bottom nav
├── screens/
│   ├── dashboard_screen.dart       # State A (Empty) & State B (Donut Chart + Stats)
│   ├── language_screen.dart        # 9-language radio selector
│   ├── login_screen.dart           # Sign In + Forgot Password
│   ├── otp_verification_screen.dart# 6-digit Pinput OTP verification
│   ├── register_screen.dart        # Registration with +91 WhatsApp & Mobile fields
│   ├── settings_screen.dart        # App Language & Change Password
│   └── welcome_video_screen.dart   # Onboarding card + YouTube video launcher
├── services/
│   ├── api_service.dart            # Centralized REST API methods
│   └── storage_service.dart        # SharedPreferences persistence
├── widgets/
│   ├── app_drawer.dart             # Navigation drawer with App Info & Logout
│   ├── calley_logo.dart            # Brand logo widget
│   ├── calling_lists_bottom_sheet.dart # Modal sheet to refresh & select lists
│   ├── user_banner_card.dart       # Top blue user greeting banner
│   └── whatsapp_action_bar.dart    # WhatsApp icon + Start Calling Now button
└── main.dart                       # App entry point & MultiProvider setup
```

## Connecting Your Live Postman API

`ApiConstants.useMockApi` in `lib/core/constants/api_constants.dart` is set to `true` by default so you can run and test the entire UI flow immediately without backend credentials.

To connect your live REST API:
1. Open `lib/core/constants/api_constants.dart`.
2. Update `baseUrl` and the endpoint paths (`register`, `sendOtp`, `verifyOtp`, `login`, `callingLists`, `listDetails`, etc.) to match your Postman collection.
3. Set `useMockApi = false`.
4. Adjust any field keys in `UserModel.fromJson`, `CallingListModel.fromJson`, or `ApiService` if your backend uses different JSON keys.

## Running the App

```bash
flutter pub get
flutter run
```
