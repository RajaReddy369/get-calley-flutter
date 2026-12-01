import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';

class LanguageScreen extends StatefulWidget {
  final bool isFromSettings;

  const LanguageScreen({
    super.key,
    this.isFromSettings = false,
  });

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late LanguageOption _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = context.read<AuthProvider>().selectedLanguage;
  }

  Future<void> _onConfirm() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.selectLanguage(_selectedLanguage);
    if (!mounted) return;

    if (widget.isFromSettings) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const languages = LanguageOption.supportedLanguages;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Text(
                'Choose Your Language',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Container(
                  width: double.infinity,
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
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: languages.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        indent: 20,
                        endIndent: 20,
                        color: AppColors.border,
                      ),
                      itemBuilder: (context, index) {
                        final lang = languages[index];
                        final isSelected = lang.code == _selectedLanguage.code;

                        return InkWell(
                          onTap: () => setState(() => _selectedLanguage = lang),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang.name,
                                        style: GoogleFonts.inter(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.darkNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        lang.nativeGreeting,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          color: AppColors.mutedSlate,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Radio<String>(
                                  value: lang.code,
                                  groupValue: _selectedLanguage.code,
                                  activeColor: AppColors.darkNavy,
                                  onChanged: (_) {
                                    setState(() => _selectedLanguage = lang);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _onConfirm,
                child: const Text('Select'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
