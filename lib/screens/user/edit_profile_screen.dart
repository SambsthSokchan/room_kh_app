import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';

/// Edit Profile screen with English / ភាសាខ្មែរ cards and 404 fallback.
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

    if (!mounted || liveUpdated == null) return;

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

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('edit_profile_title')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: lang.t('full_name'),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('full_name_required'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: lang.t('phone_number'),
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('phone_required'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      lang.t('preferred_language'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _LangCard(
                            title: 'English',
                            subtitle: 'EN',
                            selected:
                                _selectedCode == AppConstants.englishCode,
                            onTap: () => setState(
                              () => _selectedCode = AppConstants.englishCode,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _LangCard(
                            title: 'ភាសាខ្មែរ',
                            subtitle: 'KH',
                            selected: _selectedCode == AppConstants.khmerCode,
                            onTap: () => setState(
                              () => _selectedCode = AppConstants.khmerCode,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
    );
  }
}

class _LangCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LangCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:
              selected ? ThemeConfig.emeraldSoft : ThemeConfig.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? ThemeConfig.primaryEmerald : ThemeConfig.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected
                    ? ThemeConfig.primaryEmerald
                    : ThemeConfig.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: ThemeConfig.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
