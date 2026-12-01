import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/app_utils.dart';
import '../providers/auth_provider.dart';
import '../widgets/calley_logo.dart';
import 'login_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;
  final String phoneNumber;

  const OtpVerificationScreen({
    super.key,
    required this.email,
    required this.phoneNumber,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _onVerify() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      AppUtils.showSnackBar(
        context,
        'Please enter the 6-digit OTP code.',
        isError: true,
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final verified = await authProvider.verifyOtp(
      email: widget.email,
      phoneNumber: widget.phoneNumber,
      otp: otp,
    );

    if (!mounted) return;

    if (verified) {
      AppUtils.showSnackBar(
        context,
        'OTP verified successfully! Please sign in.',
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } else {
      AppUtils.showSnackBar(
        context,
        authProvider.errorMessage ?? 'Invalid OTP.',
        isError: true,
      );
    }
  }

  Future<void> _onResendOtp() async {
    final authProvider = context.read<AuthProvider>();
    final sent = await authProvider.resendOtp(
      email: widget.email,
      phoneNumber: widget.phoneNumber,
    );
    if (!mounted) return;

    if (sent) {
      AppUtils.showSnackBar(context, 'OTP resent to ${widget.email}');
    } else {
      AppUtils.showSnackBar(
        context,
        authProvider.errorMessage ?? 'Could not resend OTP.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    final defaultPinTheme = PinTheme(
      width: 48,
      height: 54,
      textStyle: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.darkNavy,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.primaryBlue, width: 1.8),
      borderRadius: BorderRadius.circular(12),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Center(child: CalleyLogo()),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Whatsapp OTP Verification',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Please ensure that the email id mentioned is valid as we have sent an OTP to your email.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        color: AppColors.mutedSlate,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 26),
                    Pinput(
                      length: 6,
                      controller: _otpController,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      keyboardType: TextInputType.number,
                      onCompleted: (_) => _onVerify(),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      widget.phoneNumber,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.email,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.mutedSlate,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Didn't receive OTP code? ",
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            color: AppColors.mutedSlate,
                          ),
                        ),
                        GestureDetector(
                          onTap: isLoading ? null : _onResendOtp,
                          child: Text(
                            'Resend OTP',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    ElevatedButton(
                      onPressed: isLoading ? null : _onVerify,
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Verify'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
