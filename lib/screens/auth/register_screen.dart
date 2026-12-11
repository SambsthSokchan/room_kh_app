import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';

/// Registration screen matching the Stitch `register` layout with Student | Worker toggle.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Student fields
  final _universityController = TextEditingController();
  final _facultyController = TextEditingController();
  final _studyYearController = TextEditingController();

  // Worker fields
  final _workplaceController = TextEditingController();
  final _occupationController = TextEditingController();
  final _jobPositionController = TextEditingController();

  UserSegment _segment = UserSegment.student;
  String _language = 'ENGLISH';
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _language = context.read<LanguageProvider>().apiLanguage;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _universityController.dispose();
    _facultyController.dispose();
    _studyYearController.dispose();
    _workplaceController.dispose();
    _occupationController.dispose();
    _jobPositionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final lang = context.read<LanguageProvider>();
    final success = await auth.register(
      fullName: _fullNameController.text,
      email: _emailController.text,
      phoneNumber: _phoneController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      userSegment: _segment,
      language: _language,
      university: _universityController.text,
      faculty: _facultyController.text,
      studyYear: _studyYearController.text,
      workplace: _workplaceController.text,
      occupation: _occupationController.text,
      jobPosition: _jobPositionController.text,
    );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('account_created_msg')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      Navigator.of(context).pop();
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
                      _CircleBackButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      const LanguageToggleChip(),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    lang.t('join_roomkh'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang.t('register_subtitle'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: ThemeConfig.textMuted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              lang.t('i_am_a'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: ThemeConfig.textDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: ThemeConfig.surfaceContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _SegmentPill(
                                      icon: Icons.school_outlined,
                                      label: lang.t('student'),
                                      selected: _segment == UserSegment.student,
                                      onTap: () => setState(
                                        () => _segment = UserSegment.student,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _SegmentPill(
                                      icon: Icons.work_outline,
                                      label: lang.t('worker'),
                                      selected: _segment == UserSegment.worker,
                                      onTap: () => setState(
                                        () => _segment = UserSegment.worker,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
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
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            _FieldLabel(lang.t('full_name')),
                            TextFormField(
                              controller: _fullNameController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                hintText: 'Sokha Chan',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) => Validators.requiredField(
                                v,
                                lang.t('full_name_required'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (_segment == UserSegment.student) ...[
                              _FieldLabel(lang.t('university_name')),
                              TextFormField(
                                controller: _universityController,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  hintText: 'Royal University of Phnom Penh (RUPP)',
                                  prefixIcon:
                                      Icon(Icons.account_balance_outlined),
                                ),
                                validator: (v) => Validators.requiredField(
                                  v,
                                  lang.t('university_required'),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextFormField(
                                      controller: _facultyController,
                                      textInputAction: TextInputAction.next,
                                      decoration: InputDecoration(
                                        labelText: lang.t('faculty'),
                                        hintText: 'Computer Science',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _studyYearController,
                                      keyboardType: TextInputType.number,
                                      textInputAction: TextInputAction.next,
                                      decoration: InputDecoration(
                                        labelText: lang.t('study_year'),
                                        hintText: '1-5',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              _FieldLabel(lang.t('workplace')),
                              TextFormField(
                                controller: _workplaceController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  hintText: lang.t('workplace'),
                                  prefixIcon: const Icon(Icons.business_outlined),
                                ),
                                validator: (v) => Validators.requiredField(
                                  v,
                                  lang.t('workplace_required'),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _occupationController,
                                      textInputAction: TextInputAction.next,
                                      decoration: InputDecoration(
                                        labelText: lang.t('occupation'),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _jobPositionController,
                                      textInputAction: TextInputAction.next,
                                      decoration: InputDecoration(
                                        labelText: lang.t('job_position'),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 12),
                            _FieldLabel(lang.t('email_short')),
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
                            const SizedBox(height: 12),
                            _FieldLabel(lang.t('phone_number')),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                hintText: '+855 12 345 678',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              validator: (v) => Validators.requiredField(
                                v,
                                lang.t('phone_required'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _language,
                              decoration: InputDecoration(
                                labelText: lang.t('preferred_language'),
                                prefixIcon: const Icon(Icons.language_outlined),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 'ENGLISH',
                                  child: Text(lang.t('english')),
                                ),
                                DropdownMenuItem(
                                  value: 'KHMER',
                                  child: Text(lang.t('khmer')),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _language = value);
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            _FieldLabel(lang.t('password_label')),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: lang.t('password_min_length'),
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
                              validator: (v) => Validators.password(
                                v,
                                minLengthMessage: lang.t('password_min_length'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _FieldLabel(lang.t('confirm_password_label')),
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: _obscureConfirm,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                hintText: '••••••••',
                                prefixIcon:
                                    const Icon(Icons.lock_reset_outlined),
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
                              ),
                              validator: (v) => Validators.confirmPassword(
                                v,
                                _passwordController.text,
                                mismatchMessage: lang.t('passwords_mismatch'),
                              ),
                            ),
                            const SizedBox(height: 20),
                            CustomButton(
                              label: lang.t('register_action'),
                              isLoading: auth.isLoading,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        lang.t('already_have_account'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: ThemeConfig.textMuted,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          lang.t('sign_in'),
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

class _CircleBackButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _CircleBackButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ThemeConfig.surfaceCard,
      shape: const CircleBorder(side: BorderSide(color: ThemeConfig.border)),
      child: IconButton(
        onPressed: onPressed,
        icon: const Icon(Icons.arrow_back_rounded, size: 20),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: ThemeConfig.textDark,
        ),
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentPill({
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
          color: selected ? ThemeConfig.surfaceCard : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? ThemeConfig.primaryEmerald
                  : ThemeConfig.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: selected
                    ? ThemeConfig.primaryEmerald
                    : ThemeConfig.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
