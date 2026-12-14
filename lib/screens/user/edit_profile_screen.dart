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

/// Edit Profile screen matching the Stitch layout with avatar, language cards, and save button.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedCode = AppConstants.englishCode;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    final lang = context.read<LanguageProvider>();
    _nameController.text = user?.fullName ?? '';
    _phoneController.text = user?.phoneNumber ?? '';
    _selectedCode = lang.languageCode;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final lang = context.read<LanguageProvider>();
    await lang.setLanguage(_selectedCode);

    final liveUpdated = await auth.updateProfile(
      fullName: _nameController.text,
      phoneNumber: _phoneController.text,
      language: lang.apiLanguage,
    );

    if (!mounted) return;
    if (liveUpdated == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? lang.t('unable_to_load_dashboard')),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          liveUpdated
              ? lang.t('profile_updated')
              : lang.t('profile_saved_local'),
        ),
        backgroundColor: liveUpdated
            ? ThemeConfig.primaryEmerald
            : ThemeConfig.warningAmber,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();
    final fullName = auth.user?.fullName ?? '';
    final initials = fullName.trim().isNotEmpty
        ? fullName
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((p) => p[0].toUpperCase())
            .join()
        : 'R';

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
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
                  Expanded(
                    child: Text(
                      lang.t('edit_profile_title'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: ThemeConfig.textDark,
                      ),
                    ),
                  ),
                  const LanguageToggleChip(),
                ],
              ),
            ),
            const Divider(height: 1, color: ThemeConfig.border),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CircleAvatar(
                                radius: 34,
                                backgroundColor: ThemeConfig.emeraldSoft,
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: ThemeConfig.primaryEmerald,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: ThemeConfig.primaryEmerald,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_outlined,
                                    color: Colors.white,
                                    size: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            fullName.isNotEmpty ? fullName : lang.t('profile'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              lang.t('full_name'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: ThemeConfig.textDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) => Validators.requiredField(
                                v,
                                lang.t('full_name_required'),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              lang.t('phone_number'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: ThemeConfig.textDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              validator: (v) => Validators.requiredField(
                                v,
                                lang.t('phone_required'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              lang.t('preferred_language'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: ThemeConfig.textDark,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _LangCard(
                                    title: 'English',
                                    selected:
                                        _selectedCode == AppConstants.englishCode,
                                    onTap: () => setState(
                                      () => _selectedCode =
                                          AppConstants.englishCode,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _LangCard(
                                    title: 'ភាសាខ្មែរ',
                                    selected:
                                        _selectedCode == AppConstants.khmerCode,
                                    onTap: () => setState(
                                      () =>
                                          _selectedCode = AppConstants.khmerCode,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.lock_outline_rounded,
                          color: ThemeConfig.primaryEmerald,
                        ),
                        title: Text(
                          lang.t('change_password_title'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context)
                            .pushNamed(RouteConfig.changePassword),
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      label: lang.t('save_changes'),
                      isLoading: auth.isLoading,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangCard extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _LangCard({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? ThemeConfig.emeraldSoft : ThemeConfig.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? ThemeConfig.primaryEmerald : ThemeConfig.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 16,
                color: ThemeConfig.primaryEmerald,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected
                    ? ThemeConfig.primaryEmerald
                    : ThemeConfig.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
