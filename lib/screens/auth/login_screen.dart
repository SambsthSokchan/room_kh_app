import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';
import 'splash_screen.dart';

/// Email & password login screen matching the Stitch `user_login_student_worker` layout.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserSegment _selectedSegment = UserSegment.student;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (success && auth.user != null) {
      Navigator.of(context).pushReplacementNamed(routeForRole(auth.user!.role));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxAuthCardWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top header: logo + RoomKH + RENTER pill + EN|KH toggle
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: ThemeConfig.primaryEmerald,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        lang.t('app_name'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: ThemeConfig.textDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: ThemeConfig.emeraldSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          lang.t('renter_badge'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: ThemeConfig.primaryEmerald,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const LanguageToggleChip(),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Headline & subtitle
                  Text(
                    lang.t('renter_sign_in'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang.t('renter_sign_in_subtitle'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: ThemeConfig.textMuted,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Login card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              lang.t('signing_in_as'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: ThemeConfig.textDark,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: ThemeConfig.surfaceContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _SegmentButton(
                                      icon: Icons.school_outlined,
                                      label: lang.t('student'),
                                      selected: _selectedSegment ==
                                          UserSegment.student,
                                      onTap: () => setState(() =>
                                          _selectedSegment =
                                              UserSegment.student),
                                    ),
                                  ),
                                  Expanded(
                                    child: _SegmentButton(
                                      icon: Icons.work_outline,
                                      label: lang.t('worker'),
                                      selected: _selectedSegment ==
                                          UserSegment.worker,
                                      onTap: () => setState(() =>
                                          _selectedSegment =
                                              UserSegment.worker),
                                    ),
                                  ),
                                ],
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
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      color: ThemeConfig.errorRed,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        auth.errorMessage!,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: ThemeConfig.errorRed,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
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
                              textInputAction: TextInputAction.next,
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
                            const SizedBox(height: 6),
                            Text(
                              lang.t('email_helper'),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: ThemeConfig.textMuted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              lang.t('password_label'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: ThemeConfig.textDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                hintText: '••••••••',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (v) => Validators.requiredField(
                                v,
                                lang.t('password_required'),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: auth.isLoading
                                    ? null
                                    : () {
                                        auth.clearErrors();
                                        Navigator.of(context).pushNamed(
                                          RouteConfig.forgotPassword,
                                        );
                                      },
                                child: Text(
                                  lang.t('forgot_password'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: ThemeConfig.primaryEmerald,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            CustomButton(
                              label: lang.t('sign_in'),
                              isLoading: auth.isLoading,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        lang.t('new_to_roomkh'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: ThemeConfig.textMuted,
                        ),
                      ),
                      TextButton(
                        onPressed: auth.isLoading
                            ? null
                            : () {
                                auth.clearErrors();
                                Navigator.of(context)
                                    .pushNamed(RouteConfig.register);
                              },
                        child: Text(
                          lang.t('create_renter_account'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: ThemeConfig.primaryEmerald,
                          ),
                        ),
                      ),
                    ],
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

class _SegmentButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? ThemeConfig.primaryEmerald : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : ThemeConfig.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : ThemeConfig.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
