import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/api_service.dart';
import '../../services/landlord_service.dart';
import '../../utils/date_utils.dart';
import '../../utils/money_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/status_badge.dart';

/// Reject booking screen matching the Stitch layout with reason radio cards.
class RejectBookingScreen extends StatefulWidget {
  final BookingModel booking;

  const RejectBookingScreen({super.key, required this.booking});

  @override
  State<RejectBookingScreen> createState() => _RejectBookingScreenState();
}

class _RejectBookingScreenState extends State<RejectBookingScreen> {
  final _noteController = TextEditingController();
  String _selectedReason = 'ROOM_ALREADY_BOOKED';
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

    final reasonText = _noteController.text.trim().isNotEmpty
        ? '$_selectedReason: ${_noteController.text.trim()}'
        : _selectedReason;

    setState(() => _isSubmitting = true);
    try {
      await context.read<LandlordService>().rejectBooking(
            token: token,
            bookingId: widget.booking.bookingId,
            reason: reasonText,
          );
      if (!mounted) return;
      await context.read<LandlordProvider>().loadBookingsAndContracts(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('booking_rejected')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: ThemeConfig.errorRed),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    final reasons = <({String code, String label})>[
      (code: 'ROOM_ALREADY_BOOKED', label: lang.t('reason_unavailable')),
      (code: 'DATES_UNAVAILABLE', label: lang.t('cancel_reason_plans')),
      (code: 'EXCEEDS_OCCUPANCY', label: lang.t('occupants_count')),
      (code: 'OTHER', label: lang.t('reason_other')),
    ];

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
                      lang.t('reject_booking'),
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
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: ThemeConfig.surfaceContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.bedroom_parent_outlined,
                              color: ThemeConfig.primaryEmerald,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.booking.roomTitle,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                                Text(
                                  '${AppDateUtils.formatShortDate(widget.booking.moveInDate)} • ${MoneyUtils.formatUsdCompact(widget.booking.monthlyRent)}${lang.t('per_mo_short')}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: ThemeConfig.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(status: widget.booking.status),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            lang.t('rejection_reason'),
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...reasons.map((r) {
                            final selected = _selectedReason == r.code;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                onTap: () =>
                                    setState(() => _selectedReason = r.code),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? ThemeConfig.emeraldSoft
                                        : ThemeConfig.surfaceCard,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? ThemeConfig.primaryEmerald
                                          : ThemeConfig.border,
                                      width: selected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        selected
                                            ? Icons.radio_button_checked_rounded
                                            : Icons
                                                .radio_button_unchecked_rounded,
                                        size: 20,
                                        color: selected
                                            ? ThemeConfig.primaryEmerald
                                            : ThemeConfig.textMuted,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          r.label,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: selected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: ThemeConfig.textDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 8),
                          Text(
                            lang.t('booking_note_optional'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _noteController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: lang.t('report_details_hint'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    label: lang.t('reject_booking'),
                    backgroundColor: ThemeConfig.errorRed,
                    isLoading: _isSubmitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      lang.t('cancel_label'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: ThemeConfig.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
