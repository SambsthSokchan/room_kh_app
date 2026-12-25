import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/language_toggle_chip.dart';

/// Step 3 of password recovery: enter and confirm the new password using the
/// 6-digit OTP passed from [VerifyOtpScreen].
class ResetPasswordScreen extends StatefulWidget {
  final String? otpCode;

  const ResetPasswordScreen({super.key, this.otpCode});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final otp = widget.otpCode?.trim() ?? '';
    if (otp.isEmpty) {
      Navigator.of(context).pushReplacementNamed(RouteConfig.verifyOtp);
      return;
    }

    final auth = context.read<AuthProvider>();
    final lang = context.read<LanguageProvider>();
    final result = await auth.resetPassword(
      resetToken: otp,
      newPassword: _newPasswordController.text,
      confirmPassword: _confirmPasswordController.text,
    );

    if (!mounted || result == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result
              ? lang.t('password_reset_success')
              : lang.t('endpoint_pending_fallback'),
        ),
        backgroundColor:
            result ? ThemeConfig.primaryEmerald : ThemeConfig.warningAmber,
      ),
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      RouteConfig.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();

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
                                Icons.lock_reset_rounded,
                                color: ThemeConfig.primaryEmerald,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            lang.t('reset_password_title'),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            lang.t('reset_password_subtitle'),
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
                                    CustomTextField(
                                      controller: _newPasswordController,
                                      label: lang.t('new_password_label'),
                                      hint: lang.t('password_min_length'),
                                      prefixIcon: Icons.lock_outline,
                                      obscureText: _obscureNew,
                                      textInputAction: TextInputAction.next,
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(
                                          () => _obscureNew = !_obscureNew,
                                        ),
                                        icon: Icon(
                                          _obscureNew
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                      validator: (v) => Validators.password(
                                        v,
                                        minLengthMessage:
                                            lang.t('password_min_length'),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    CustomTextField(
                                      controller: _confirmPasswordController,
                                      label:
                                          lang.t('confirm_new_password_label'),
                                      hint: '••••••••',
                                      prefixIcon: Icons.lock_reset_outlined,
                                      obscureText: _obscureConfirm,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(
                                          () => _obscureConfirm =
                                              !_obscureConfirm,
                                        ),
                                        icon: Icon(
                                          _obscureConfirm
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                      validator: (v) =>
                                          Validators.confirmPassword(
                                        v,
                                        _newPasswordController.text,
                                        mismatchMessage:
                                            lang.t('passwords_mismatch'),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    CustomButton(
                                      label: lang.t('reset_password_action'),
                                      isLoading: auth.isLoading,
                                      onPressed: _submit,
                                    ),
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
