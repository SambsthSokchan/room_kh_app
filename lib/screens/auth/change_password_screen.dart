import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/language_toggle_chip.dart';

/// Change Password screen matching the Stitch layout with strength meter & rules.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _newController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _hasMinLength => _newController.text.length >= 8;
  bool get _hasUpperAndNumber =>
      RegExp(r'[A-Z]').hasMatch(_newController.text) &&
      RegExp(r'[0-9]').hasMatch(_newController.text);
  bool get _hasSymbol =>
      RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(_newController.text);

  int get _strengthScore {
    if (_newController.text.isEmpty) return 0;
    int score = 1;
    if (_hasMinLength) score++;
    if (_hasUpperAndNumber) score++;
    if (_hasSymbol) score++;
    return score;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final lang = context.read<LanguageProvider>();
    final result = await auth.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
      confirmPassword: _confirmController.text,
    );

    if (!mounted || result == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result
              ? lang.t('password_changed_success')
              : lang.t('endpoint_pending_fallback'),
        ),
        backgroundColor:
            result ? ThemeConfig.primaryEmerald : ThemeConfig.warningAmber,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();
    final score = _strengthScore;

    final Color strengthColor = score <= 1
        ? ThemeConfig.errorRed
        : score == 2
            ? ThemeConfig.warningAmber
            : ThemeConfig.primaryEmerald;

    final String strengthLabel = score <= 1
        ? lang.t('password_strength_weak')
        : score == 2
            ? lang.t('password_strength_fair')
            : lang.t('password_strength_strong');

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                      const SizedBox(width: 12),
                      Text(
                        lang.t('change_password_title'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: ThemeConfig.textDark,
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
                        Icons.verified_user_outlined,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    lang.t('update_password_heading'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang.t('change_password_subtitle'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: ThemeConfig.textMuted,
                    ),
                  ),
                  const SizedBox(height: 20),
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
                            CustomTextField(
                              controller: _currentController,
                              label: lang.t('current_password_label'),
                              hint: '••••••••',
                              prefixIcon: Icons.lock_outline,
                              obscureText: _obscureCurrent,
                              textInputAction: TextInputAction.next,
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscureCurrent = !_obscureCurrent,
                                ),
                                icon: Icon(
                                  _obscureCurrent
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              validator: (v) => Validators.requiredField(
                                v,
                                lang.t('current_password_required'),
                              ),
                            ),
                            const SizedBox(height: 14),
                            CustomTextField(
                              controller: _newController,
                              label: lang.t('new_password_label'),
                              hint: '••••••••',
                              prefixIcon: Icons.lock_outline,
                              obscureText: _obscureNew,
                              textInputAction: TextInputAction.next,
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscureNew = !_obscureNew),
                                icon: Icon(
                                  _obscureNew
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              validator: (v) => Validators.password(
                                v,
                                minLengthMessage: lang.t('password_min_length'),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: List.generate(4, (index) {
                                final active = index < score;
                                return Expanded(
                                  child: Container(
                                    height: 4,
                                    margin: EdgeInsets.only(
                                      right: index < 3 ? 6 : 0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? strengthColor
                                          : ThemeConfig.border,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            if (score > 0) ...[
                              const SizedBox(height: 6),
                              Text(
                                strengthLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: strengthColor,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            CustomTextField(
                              controller: _confirmController,
                              label: lang.t('confirm_new_password_label'),
                              hint: '••••••••',
                              prefixIcon: Icons.lock_reset_outlined,
                              obscureText: _obscureConfirm,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              validator: (v) => Validators.confirmPassword(
                                v,
                                _newController.text,
                                mismatchMessage: lang.t('passwords_mismatch'),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: ThemeConfig.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: ThemeConfig.border.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                              child: Column(
                                children: [
                                  _RuleRow(
                                    label: lang.t('password_rule_length'),
                                    satisfied: _hasMinLength,
                                  ),
                                  const SizedBox(height: 6),
                                  _RuleRow(
                                    label: lang.t('password_rule_upper_num'),
                                    satisfied: _hasUpperAndNumber,
                                  ),
                                  const SizedBox(height: 6),
                                  _RuleRow(
                                    label: lang.t('password_rule_symbol'),
                                    satisfied: _hasSymbol,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            CustomButton(
                              label: lang.t('update_password_action'),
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
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  final String label;
  final bool satisfied;

  const _RuleRow({required this.label, required this.satisfied});

  @override
  Widget build(BuildContext context) {
    final color =
        satisfied ? ThemeConfig.primaryEmerald : ThemeConfig.textMuted;
    return Row(
      children: [
        Icon(
          satisfied
              ? Icons.check_circle_outline_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: color,
              fontWeight: satisfied ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
