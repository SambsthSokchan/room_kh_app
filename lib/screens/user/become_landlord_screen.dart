import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/renter_tenancy_provider.dart';
import '../../services/api_service.dart';
import '../../services/landlord_upgrade_service.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/status_badge.dart';

/// Landlord upgrade application screen wired to `/api/landlord-upgrade-requests`.
class BecomeLandlordScreen extends StatefulWidget {
  const BecomeLandlordScreen({super.key});

  @override
  State<BecomeLandlordScreen> createState() => _BecomeLandlordScreenState();
}

class _BecomeLandlordScreenState extends State<BecomeLandlordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _cityController = TextEditingController(text: 'Phnom Penh');
  final _districtController = TextEditingController();
  final _addressController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _picker = ImagePicker();

  String _businessType = 'INDIVIDUAL';
  String _idType = 'NATIONAL_ID';
  XFile? _idPhoto;
  XFile? _businessPhoto;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null && token.isNotEmpty) {
        context.read<RenterTenancyProvider>().loadUpgradeRequests(token);
      }
    });
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _addressController.dispose();
    _idNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required bool isIdPhoto}) async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file == null || !mounted) return;
    setState(() {
      if (isIdPhoto) {
        _idPhoto = file;
      } else {
        _businessPhoto = file;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await context.read<LandlordUpgradeService>().submitRequest(
            token: token,
            businessName: _businessNameController.text,
            businessType: _businessType,
            city: _cityController.text,
            district: _districtController.text,
            address: _addressController.text,
            idType: _idType,
            idNumber: _idNumberController.text,
            idDocumentPath: _idPhoto?.path,
            businessPhotoPath: _businessPhoto?.path,
          );
      if (!mounted) return;
      await context.read<RenterTenancyProvider>().loadUpgradeRequests(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('upgrade_submitted')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final requests = context.watch<RenterTenancyProvider>().upgradeRequests;
    final latest = requests.isNotEmpty ? requests.first : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('become_landlord_title')),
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
            if (latest != null) ...[
              Card(
                color: ThemeConfig.warningContainer.withValues(alpha: 0.6),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              lang.t('application_status'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          StatusBadge(status: latest.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(latest.businessName),
                      if (latest.reviewNote.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          latest.reviewNote,
                          style: const TextStyle(
                            fontSize: 13,
                            color: ThemeConfig.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _businessNameController,
                      decoration: InputDecoration(
                        labelText: lang.t('business_name'),
                      ),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('business_name_required'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _businessType,
                      decoration: InputDecoration(
                        labelText: lang.t('business_type'),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'INDIVIDUAL',
                          child: Text(lang.t('business_individual')),
                        ),
                        DropdownMenuItem(
                          value: 'COMPANY',
                          child: Text(lang.t('business_company')),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _businessType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _cityController,
                            decoration: InputDecoration(
                              labelText: lang.t('city'),
                            ),
                            validator: (v) => Validators.requiredField(
                              v,
                              lang.t('address_required'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _districtController,
                            decoration: InputDecoration(
                              labelText: lang.t('district'),
                            ),
                            validator: (v) => Validators.requiredField(
                              v,
                              lang.t('address_required'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      decoration: InputDecoration(
                        labelText: lang.t('address_label'),
                      ),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('address_required'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _idType,
                      decoration: InputDecoration(labelText: lang.t('id_type')),
                      items: [
                        DropdownMenuItem(
                          value: 'NATIONAL_ID',
                          child: Text(lang.t('id_national')),
                        ),
                        DropdownMenuItem(
                          value: 'PASSPORT',
                          child: Text(lang.t('id_passport')),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _idType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _idNumberController,
                      decoration: InputDecoration(
                        labelText: lang.t('id_number'),
                      ),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('id_number_required'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () => _pickPhoto(isIdPhoto: true),
                      icon: const Icon(Icons.badge_outlined),
                      label: Text(lang.t('upload_id_photo')),
                    ),
                    if (_idPhoto != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(_idPhoto!.path),
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _pickPhoto(isIdPhoto: false),
                      icon: const Icon(Icons.apartment_outlined),
                      label: Text(lang.t('upload_business_photo')),
                    ),
                    if (_businessPhoto != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(_businessPhoto!.path),
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: lang.t('submit_upgrade_request'),
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
