import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';

class AppUtils {
  AppUtils._();

  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isError ? AppColors.errorRed : AppColors.darkNavy,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  static Future<void> launchExternalUrl(
    BuildContext context,
    String urlString,
  ) async {
    final uri = Uri.tryParse(urlString);
    if (uri == null) {
      showSnackBar(context, 'Invalid URL', isError: true);
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        showSnackBar(context, 'Could not open $urlString', isError: true);
      }
    } catch (_) {
      if (context.mounted) {
        showSnackBar(context, 'Unable to launch link', isError: true);
      }
    }
  }

  static Future<void> dialPhoneNumber(
    BuildContext context,
    String phoneNumber,
  ) async {
    final sanitized = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: sanitized);
    try {
      final launched = await launchUrl(uri);
      if (!launched && context.mounted) {
        showSnackBar(
          context,
          'Could not open phone dialer for $phoneNumber',
          isError: true,
        );
      }
    } catch (_) {
      if (context.mounted) {
        showSnackBar(context, 'Phone dialer unavailable', isError: true);
      }
    }
  }
}
