import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';

/// Step 2 of password recovery: collect the 6-digit OTP code before
/// advancing to [ResetPasswordScreen].
class VerifyOtpScreen extends StatefulWidget {
  final String? email;

  const VerifyOtpScreen({super.key, this.email});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _continueToNewPassword() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthProvider>().clearErrors();
    Navigator.of(context).pushNamed(
      RouteConfig.resetPassword,
      arguments: _otpController.text.trim(),
    );
  }

  Future<void> _resendCode() async {
    final email = widget.email?.trim();
    if (email == null || email.isEmpty) return;

    final auth = context.read<AuthProvider>();
    final lang = context.read<LanguageProvider>();
    final result = await auth.forgotPassword(email: email);
    if (!mounted || result == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result
              ? lang.t('reset_code_sent')
              : lang.t('endpoint_pending_fallback'),
        ),
        backgroundColor:
            result ? ThemeConfig.primaryEmerald : ThemeConfig.warningAmber,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();
    final hasEmail = widget.email != null && widget.email!.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxAuthCardWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Material(
                        color: ThemeConfig.surfaceCard,
                        shape: const CircleBorder(
                          side: BorderSide(color: ThemeConfig.border),
                        ),
                        child: IconButton(
                          onPressed: () {
                            auth.clearErrors();
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        ),
                      ),
                      const Spacer(),
                      const LanguageToggleChip(),
                    ],
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 24, bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: ThemeConfig.emeraldSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.mark_email_read_outlined,
                                color: ThemeConfig.primaryEmerald,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            lang.t('verify_otp_title'),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            hasEmail
                                ? '${lang.t('verify_otp_subtitle_email')} ${widget.email!.trim()}'
                                : lang.t('verify_otp_subtitle'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: ThemeConfig.textMuted,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (auth.errorMessage != null) ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: ThemeConfig.errorContainer,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          auth.errorMessage!,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: ThemeConfig.errorRed,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                    ],
                                    Text(
                                      lang.t('reset_token_label'),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: ThemeConfig.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: _otpController,
                                      autofocus: true,
                                      textAlign: TextAlign.center,
                                      keyboardType: TextInputType.number,
                                      textInputAction: TextInputAction.done,
                                      maxLength: 6,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      style: const TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 12,
                                        color: ThemeConfig.textDark,
                                      ),
                                      onFieldSubmitted: (_) =>
                                          _continueToNewPassword(),
                                      decoration: const InputDecoration(
                                        hintText: '000000',
                                        hintStyle: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 12,
                                          color: ThemeConfig.border,
                                        ),
                                        counterText: '',
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 16,
                                        ),
                                      ),
                                      validator: (v) => Validators.otpCode(
                                        v,
                                        requiredMessage:
                                            lang.t('reset_token_required'),
                                        invalidMessage:
                                            lang.t('reset_otp_invalid'),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    CustomButton(
                                      label: lang.t('verify_otp_continue'),
                                      icon: Icons.arrow_forward_rounded,
                                      onPressed: _continueToNewPassword,
                                    ),
                                    if (hasEmail) ...[
                                      const SizedBox(height: 14),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            lang.t('didnt_receive_code'),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: ThemeConfig.textMuted,
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: auth.isLoading
                                                ? null
                                                : _resendCode,
                                            child: Text(
                                              lang.t('resend_otp'),
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    ThemeConfig.primaryEmerald,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        auth.clearErrors();
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          RouteConfig.login,
                          (_) => false,
                        );
                      },
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        size: 16,
                        color: ThemeConfig.primaryEmerald,
                      ),
                      label: Text(
                        lang.t('back_to_sign_in'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: ThemeConfig.primaryEmerald,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
