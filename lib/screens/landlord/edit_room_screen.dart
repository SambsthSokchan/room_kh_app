import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/room_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/api_service.dart';
import '../../services/landlord_service.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/room_photo_grid_card.dart';

/// Edit Room screen matching the Stitch `Edit Room` layout with status dropdown & photo grid.
class EditRoomScreen extends StatefulWidget {
  final RoomModel room;

  const EditRoomScreen({super.key, required this.room});

  @override
  State<EditRoomScreen> createState() => _EditRoomScreenState();
}

class _EditRoomScreenState extends State<EditRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _rentController;
  late final TextEditingController _cityController;
  late final TextEditingController _districtController;
  late final TextEditingController _addressController;
  late final TextEditingController _uniController;
  late final TextEditingController _descController;

  late String _roomType;
  late String _status;
  late final List<String> _photos;
  late final Set<String> _selectedFacilities;
  bool _isSaving = false;

  static const List<String> _availableFacilities = [
    'Wi-Fi',
    'AC',
    'Parking',
    'Private Bath',
    'Fan',
    'Laundry',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.room.title);
    _rentController = TextEditingController(
      text: widget.room.monthlyRent.toStringAsFixed(0),
    );
    _cityController = TextEditingController(text: widget.room.city);
    _districtController = TextEditingController(text: widget.room.district);
    _addressController = TextEditingController(text: widget.room.address);
    _uniController = TextEditingController(text: widget.room.nearbyUniversity);
    _descController = TextEditingController(text: widget.room.description);
    _roomType =
        widget.room.roomType.isNotEmpty ? widget.room.roomType : 'SINGLE_ROOM';
    _status = widget.room.status.isNotEmpty ? widget.room.status : 'VACANT';
    _photos = widget.room.photos.map((p) => p.photoUrl).toList();
    _selectedFacilities =
        widget.room.facilities.map((f) => f.facilityName).toSet();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _rentController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _addressController.dispose();
    _uniController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(String newStatus) async {
    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      await context.read<LandlordService>().updateRoomStatus(
            token: token,
            roomId: widget.room.roomId,
            status: newStatus,
          );
      if (!mounted) return;
      setState(() => _status = newStatus);
      await context.read<LandlordProvider>().loadMyRooms(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('room_status_updated')),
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
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _saveDetails() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      final live = await context.read<LandlordService>().updateRoom(
            token: token,
            roomId: widget.room.roomId,
            title: _titleController.text,
            description: _descController.text,
            roomType: _roomType,
            monthlyRent: double.tryParse(_rentController.text.trim()) ?? 0,
            city: _cityController.text,
            district: _districtController.text,
            address: _addressController.text,
            nearbyUniversity: _uniController.text,
          );
      if (!mounted) return;
      await context.read<LandlordProvider>().loadMyRooms(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            live ? lang.t('room_updated') : lang.t('room_edit_fallback'),
          ),
          backgroundColor:
              live ? ThemeConfig.primaryEmerald : ThemeConfig.warningAmber,
        ),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: Material(
            color: ThemeConfig.surfaceCard,
            shape: const CircleBorder(
              side: BorderSide(color: ThemeConfig.border),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
            ),
          ),
        ),
        title: Text(lang.t('edit_room')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Center(
              child: PopupMenuButton<String>(
                enabled: !_isSaving,
                onSelected: _updateStatus,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'VACANT', child: Text('VACANT')),
                  PopupMenuItem(value: 'OCCUPIED', child: Text('OCCUPIED')),
                  PopupMenuItem(value: 'INACTIVE', child: Text('INACTIVE')),
                ],
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: ThemeConfig.emeraldSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _status.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: ThemeConfig.primaryEmerald,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            RoomPhotoGridCard(
              photoItems: _photos,
              onAdd: (added) => setState(() => _photos.addAll(added)),
              onRemove: (i) => setState(() => _photos.removeAt(i)),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration:
                          InputDecoration(labelText: lang.t('room_title')),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('room_title_required'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _rentController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: lang.t('monthly_rent_usd'),
                            ),
                            validator: (v) => Validators.requiredField(
                              v,
                              lang.t('rent_required'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _districtController,
                            decoration:
                                InputDecoration(labelText: lang.t('district')),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _uniController,
                      decoration: InputDecoration(
                        labelText: lang.t('nearby_university'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.t('facilities'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableFacilities.map((f) {
                        final selected = _selectedFacilities.contains(f);
                        return FilterChip(
                          label: Text(
                            f,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : ThemeConfig.textDark,
                            ),
                          ),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: ThemeConfig.primaryEmerald,
                          backgroundColor: ThemeConfig.surfaceCard,
                          side: selected
                              ? BorderSide.none
                              : const BorderSide(color: ThemeConfig.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onSelected: (value) {
                            setState(() {
                              if (value) {
                                _selectedFacilities.add(f);
                              } else {
                                _selectedFacilities.remove(f);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: ThemeConfig.surfaceCard,
            border: Border(top: BorderSide(color: ThemeConfig.border)),
          ),
          child: CustomButton(
            label: lang.t('save_room_changes'),
            isLoading: _isSaving,
            onPressed: _saveDetails,
          ),
        ),
      ),
    );
  }
}
