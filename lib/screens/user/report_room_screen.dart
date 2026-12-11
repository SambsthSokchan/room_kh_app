import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/room_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/api_service.dart';
import '../../services/report_service.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';

/// Report Room screen wired to `POST /api/room-reports` with optional photo evidence.
class ReportRoomScreen extends StatefulWidget {
  final RoomModel room;

  const ReportRoomScreen({super.key, required this.room});

  @override
  State<ReportRoomScreen> createState() => _ReportRoomScreenState();
}

class _ReportRoomScreenState extends State<ReportRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _detailsController = TextEditingController();
  final _picker = ImagePicker();

  String _selectedReason = 'MISLEADING_INFO';
  XFile? _evidencePhoto;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null && mounted) {
      setState(() => _evidencePhoto = file);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await context.read<ReportService>().submitRoomReport(
            token: token,
            roomId: widget.room.roomId,
            reason: _selectedReason,
            description: _detailsController.text,
            evidenceImagePath: _evidencePhoto?.path,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('report_submitted')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      Navigator.of(context).pop();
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

    final reasons = <({String code, String label})>[
      (code: 'MISLEADING_INFO', label: lang.t('reason_misleading')),
      (code: 'UNAVAILABLE', label: lang.t('reason_unavailable')),
      (code: 'SCAM_SUSPECTED', label: lang.t('reason_scam')),
      (code: 'SAFETY_ISSUE', label: lang.t('reason_safety')),
      (code: 'OTHER', label: lang.t('reason_other')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('report_room')),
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
              child: ListTile(
                leading: const Icon(
                  Icons.bedroom_parent_outlined,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(
                  widget.room.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(widget.room.district),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              lang.t('report_reason'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _selectedReason,
              onChanged: (value) {
                if (value != null) setState(() => _selectedReason = value);
              },
              child: Column(
                children: reasons
                    .map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: RadioListTile<String>(
                            value: r.code,
                            activeColor: ThemeConfig.primaryEmerald,
                            title: Text(
                              r.label,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _detailsController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: lang.t('report_details_label'),
                hintText: lang.t('report_details_hint'),
              ),
              validator: (v) => Validators.requiredField(
                v,
                lang.t('report_details_required'),
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickPhoto,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(lang.t('attach_evidence_optional')),
            ),
            if (_evidencePhoto != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_evidencePhoto!.path),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 20),
            CustomButton(
              label: lang.t('submit_report'),
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
