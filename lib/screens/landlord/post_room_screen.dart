import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/api_service.dart';
import '../../services/landlord_service.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/room_photo_grid_card.dart';

/// Post New Room screen matching the Stitch `Post New Room` layout.
class PostRoomScreen extends StatefulWidget {
  const PostRoomScreen({super.key});

  @override
  State<PostRoomScreen> createState() => _PostRoomScreenState();
}

class _PostRoomScreenState extends State<PostRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _rentController = TextEditingController();
  final _cityController = TextEditingController(text: 'Phnom Penh');
  final _districtController = TextEditingController();
  final _addressController = TextEditingController();
  final _uniController = TextEditingController();
  final _descController = TextEditingController();

  String _roomType = 'SINGLE_ROOM';
  final Set<String> _selectedFacilities = {'Wi-Fi', 'AC', 'Parking'};
  final List<String> _photos = [];
  bool _isSubmitting = false;

  static const List<String> _availableFacilities = [
    'Wi-Fi',
    'AC',
    'Parking',
    'Private Bath',
    'Fan',
    'Laundry',
  ];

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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await context.read<LandlordService>().createRoom(
            token: token,
            title: _titleController.text,
            description: _descController.text,
            roomType: _roomType,
            monthlyRent: double.tryParse(_rentController.text.trim()) ?? 0,
            city: _cityController.text,
            district: _districtController.text,
            address: _addressController.text,
            nearbyUniversity: _uniController.text,
            facilities: _selectedFacilities.toList(),
            photoUrls: _photos,
          );
      if (!mounted) return;
      await context.read<LandlordProvider>().loadMyRooms(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('room_created')),
          backgroundColor: ThemeConfig.primaryEmerald,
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
      if (mounted) setState(() => _isSubmitting = false);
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
        title: Text(lang.t('post_new_room')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ThemeConfig.emeraldSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  lang.t('draft_badge'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ThemeConfig.primaryEmerald,
                  ),
                ),
              ),
            ),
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: lang.t('room_title'),
                        hintText: 'Bright Single Room Near RUPP',
                      ),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('room_title_required'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _roomType,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: lang.t('room_type'),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'SINGLE_ROOM',
                                child: Text('Single Room'),
                              ),
                              DropdownMenuItem(
                                value: 'SHARED_ROOM',
                                child: Text('Shared Room'),
                              ),
                              DropdownMenuItem(
                                value: 'STUDIO',
                                child: Text('Studio'),
                              ),
                              DropdownMenuItem(
                                value: 'APARTMENT',
                                child: Text('Apartment'),
                              ),
                              DropdownMenuItem(
                                value: 'HOUSE',
                                child: Text('House'),
                              ),
                              DropdownMenuItem(
                                value: 'BOARDING_HOUSE',
                                child: Text('Boarding House'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _roomType = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _rentController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: lang.t('monthly_rent_usd'),
                              hintText: '120',
                            ),
                            validator: (v) => Validators.requiredField(
                              v,
                              lang.t('rent_required'),
                            ),
                          ),
                        ),
                      ],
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
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _cityController,
                            decoration:
                                InputDecoration(labelText: lang.t('city')),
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
                              hintText: 'Toul Kork',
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
                    TextFormField(
                      controller: _uniController,
                      decoration: InputDecoration(
                        labelText: lang.t('nearby_university'),
                        hintText: 'Royal University of Phnom Penh (RUPP)',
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
                      lang.t('facilities_included'),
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
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: lang.t('description'),
                  ),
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
            label: lang.t('publish_room'),
            icon: Icons.upload_rounded,
            isLoading: _isSubmitting,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }
}
