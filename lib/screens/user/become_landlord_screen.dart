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
  final _contactNumberController = TextEditingController();
  final _cityController = TextEditingController(text: 'Phnom Penh');
  final _districtController = TextEditingController();
  final _addressController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _picker = ImagePicker();

  String _businessType = 'RENTAL_HOUSE';
  String _idType = 'NATIONAL_ID';
  XFile? _idPhoto;
  XFile? _businessPhoto;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _contactNumberController.text =
        context.read<AuthProvider>().user?.phoneNumber ?? '';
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
    _contactNumberController.dispose();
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

    if (_idPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('upload_id_photo')),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
      return;
    }

    final safeBusinessType = const {
      'RENTAL_HOUSE',
      'BOARDING_HOUSE',
      'APARTMENT',
      'OTHER',
    }.contains(_businessType)
        ? _businessType
        : 'RENTAL_HOUSE';

    setState(() => _isSubmitting = true);
    try {
      await context.read<LandlordUpgradeService>().submitRequest(
            token: token,
            businessName: _businessNameController.text,
            businessType: safeBusinessType,
            contactNumber: _contactNumberController.text,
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
                      lang.t('become_landlord_title'),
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
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ThemeConfig.emeraldSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lang.t('become_landlord_title'),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: ThemeConfig.primaryEmerald,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 16,
                                color: ThemeConfig.primaryEmerald,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  lang.t('become_landlord_banner_desc'),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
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
                    TextFormField(
                      controller: _contactNumberController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: lang.t('contact_phone'),
                      ),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('phone_required'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: const {
                        'RENTAL_HOUSE',
                        'BOARDING_HOUSE',
                        'APARTMENT',
                        'OTHER',
                      }.contains(_businessType)
                          ? _businessType
                          : 'RENTAL_HOUSE',
                      decoration: InputDecoration(
                        labelText: lang.t('business_type'),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: 'RENTAL_HOUSE',
                          child: Text('Rental House'),
                        ),
                        const DropdownMenuItem(
                          value: 'BOARDING_HOUSE',
                          child: Text('Boarding House'),
                        ),
                        DropdownMenuItem(
                          value: 'APARTMENT',
                          child: Text(lang.t('room_type_apartment')),
                        ),
                        DropdownMenuItem(
                          value: 'OTHER',
                          child: Text(lang.t('other')),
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
            ),
          ],
        ),
      ),
    );
  }
}
