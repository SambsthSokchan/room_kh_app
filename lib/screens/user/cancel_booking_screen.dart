import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/renter_tenancy_provider.dart';
import '../../services/api_service.dart';
import '../../services/booking_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';

/// Cancel booking screen wired to `PATCH /api/bookings/{id}/cancel`.
class CancelBookingScreen extends StatefulWidget {
  final BookingModel booking;

  const CancelBookingScreen({super.key, required this.booking});

  @override
  State<CancelBookingScreen> createState() => _CancelBookingScreenState();
}

class _CancelBookingScreenState extends State<CancelBookingScreen> {
  final _noteController = TextEditingController();
  String _selectedReason = 'PLANS_CHANGED';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await context.read<BookingService>().cancelBooking(
            token: token,
            bookingId: widget.booking.bookingId,
            reason: _selectedReason,
            note: _noteController.text,
          );
      if (!mounted) return;
      await context
          .read<RenterTenancyProvider>()
          .loadBookingsAndPayments(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('booking_cancelled')),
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

    final reasons = <({String code, String label})>[
      (code: 'PLANS_CHANGED', label: lang.t('cancel_reason_plans')),
      (code: 'FOUND_OTHER_ROOM', label: lang.t('cancel_reason_found_other')),
      (code: 'PRICE_MISMATCH', label: lang.t('cancel_reason_price')),
      (code: 'OTHER', label: lang.t('cancel_reason_other')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('cancel_booking')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text(
                widget.booking.roomTitle,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(widget.booking.roomDistrict),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            lang.t('cancel_booking_reason'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
                          title: Text(r.label),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: lang.t('booking_note_optional'),
            ),
          ),
          const SizedBox(height: 20),
          CustomButton(
            label: lang.t('confirm_cancel_booking'),
            isLoading: _isSubmitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
