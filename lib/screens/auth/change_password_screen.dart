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

/// Change Password screen for authenticated users with 404 fallback support.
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
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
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

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('change_password_title')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxAuthCardWidth,
              ),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          lang.t('change_password_title'),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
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
                        const SizedBox(height: 18),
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
                        const SizedBox(height: 12),
                        CustomTextField(
                          controller: _newController,
                          label: lang.t('new_password_label'),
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
                        const SizedBox(height: 12),
                        CustomTextField(
                          controller: _confirmController,
                          label: lang.t('confirm_new_password_label'),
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
            ),
          ),
        ),
      ),
    );
  }
}
