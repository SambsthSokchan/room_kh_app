import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/room_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/renter_tenancy_provider.dart';
import '../../services/api_service.dart';
import '../../services/booking_service.dart';
import '../../utils/date_utils.dart';
import '../../utils/money_utils.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';

/// Booking request form wired to `POST /api/bookings`.
class BookingRequestScreen extends StatefulWidget {
  final RoomModel room;

  const BookingRequestScreen({super.key, required this.room});

  @override
  State<BookingRequestScreen> createState() => _BookingRequestScreenState();
}

class _BookingRequestScreenState extends State<BookingRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _moveInDate = DateTime.now().add(const Duration(days: 3));
  DateTime? _moveOutDate;
  int _occupants = 1;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final phone = context.read<AuthProvider>().user?.phoneNumber ?? '';
    _phoneController.text = phone;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isMoveIn}) async {
    final initial = isMoveIn
        ? _moveInDate
        : (_moveOutDate ?? _moveInDate.add(const Duration(days: 180)));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 1095)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isMoveIn) {
        _moveInDate = picked;
      } else {
        _moveOutDate = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final lang = context.read<LanguageProvider>();
    final token = auth.token;
    if (token == null || token.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await context.read<BookingService>().createBooking(
            token: token,
            roomId: widget.room.roomId,
            moveInDate: _moveInDate,
            moveOutDate: _moveOutDate,
            occupantCount: _occupants,
            contactPhone: _phoneController.text,
            note: _noteController.text,
          );
      if (!mounted) return;
      await context.read<RenterTenancyProvider>().loadBookingsAndPayments(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('booking_submitted')),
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
        title: Text(lang.t('booking_request_title')),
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
                subtitle: Text(
                  '${widget.room.district} • ${MoneyUtils.formatUsdCompact(widget.room.monthlyRent)}${lang.t('per_mo_short')}',
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.calendar_today_outlined,
                        color: ThemeConfig.primaryEmerald,
                      ),
                      title: Text(lang.t('move_in_date')),
                      subtitle: Text(AppDateUtils.formatShortDate(_moveInDate)),
                      trailing: const Icon(Icons.edit_calendar_outlined),
                      onTap: () => _pickDate(isMoveIn: true),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.event_outlined,
                        color: ThemeConfig.textMuted,
                      ),
                      title: Text(lang.t('move_out_date_optional')),
                      subtitle: Text(
                        _moveOutDate == null
                            ? '-'
                            : AppDateUtils.formatShortDate(_moveOutDate),
                      ),
                      trailing: const Icon(Icons.edit_calendar_outlined),
                      onTap: () => _pickDate(isMoveIn: false),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.group_outlined,
                            color: ThemeConfig.primaryEmerald,
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: Text(lang.t('occupants_count'))),
                          IconButton(
                            onPressed: _occupants > 1
                                ? () => setState(() => _occupants--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$_occupants',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          IconButton(
                            onPressed: _occupants < 6
                                ? () => setState(() => _occupants++)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: lang.t('contact_phone'),
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('phone_required'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: lang.t('booking_note_optional'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: lang.t('submit_booking_request'),
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
