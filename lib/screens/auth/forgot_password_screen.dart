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

/// Forgot Password screen matching the Stitch `forgot_password` layout.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final lang = context.read<LanguageProvider>();
    final result = await auth.forgotPassword(email: _emailController.text);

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
    Navigator.of(context).pushNamed(
      RouteConfig.verifyOtp,
      arguments: _emailController.text.trim(),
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
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        ),
                      ),
                      const Spacer(),
                      const LanguageToggleChip(),
                    ],
                  ),
                  const SizedBox(height: 24),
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
                    lang.t('forgot_password_title'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang.t('forgot_password_subtitle'),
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
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (auth.errorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: ThemeConfig.errorContainer,
                                  borderRadius: BorderRadius.circular(10),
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
                              lang.t('email_short'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: ThemeConfig.textDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                hintText: lang.t('email_hint'),
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: (v) => Validators.email(
                                v,
                                requiredMessage: lang.t('email_required'),
                                invalidMessage: lang.t('email_invalid'),
                              ),
                            ),
                            const SizedBox(height: 18),
                            CustomButton(
                              label: lang.t('send_reset_code'),
                              icon: Icons.send_outlined,
                              isLoading: auth.isLoading,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        auth.clearErrors();
                        Navigator.of(context).pop();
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
