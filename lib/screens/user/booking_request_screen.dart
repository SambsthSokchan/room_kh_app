import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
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
import '../../widgets/status_badge.dart';

/// Booking request & confirmation screen matching the Stitch `Book Room` layout.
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
  int _durationMonths = 12;
  int _occupants = 1;
  String _paymentMethod = 'ABA_KHQR';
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

  DateTime get _computedMoveOutDate => DateTime(
        _moveInDate.year,
        _moveInDate.month + _durationMonths,
        _moveInDate.day,
      );

  Future<void> _pickMoveInDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _moveInDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 1095)),
    );
    if (picked == null || !mounted) return;
    setState(() => _moveInDate = picked);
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
            moveOutDate: _computedMoveOutDate,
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
    final firstMonthRent = widget.room.monthlyRent;
    final securityDeposit = widget.room.monthlyRent;
    final totalDue = firstMonthRent + securityDeposit;

    final subtitleParts = <String>[
      if (widget.room.address.isNotEmpty) widget.room.address,
      if (widget.room.nearbyUniversity.isNotEmpty) widget.room.nearbyUniversity,
    ];

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Column(
          children: [
            // Stitch header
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.t('booking_request_title'),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: ThemeConfig.textDark,
                          ),
                        ),
                        Text(
                          lang.t('booking_request_subtitle'),
                          style: const TextStyle(
                            fontSize: 12,
                            color: ThemeConfig.textMuted,
                          ),
                        ),
                      ],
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
                    // Room summary card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 64,
                                height: 64,
                                child: widget.room.primaryPhotoUrl != null
                                    ? (!widget.room.primaryPhotoUrl!
                                                .startsWith('http') &&
                                            !kIsWeb
                                        ? Image.file(
                                            File(widget.room.primaryPhotoUrl!),
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                Container(
                                              color:
                                                  ThemeConfig.surfaceContainer,
                                              child: const Icon(
                                                Icons.bedroom_parent_outlined,
                                                color: ThemeConfig.textMuted,
                                              ),
                                            ),
                                          )
                                        : CachedNetworkImage(
                                            imageUrl:
                                                widget.room.primaryPhotoUrl!,
                                            fit: BoxFit.cover,
                                            errorWidget: (_, _, _) => Container(
                                              color:
                                                  ThemeConfig.surfaceContainer,
                                              child: const Icon(
                                                Icons.bedroom_parent_outlined,
                                                color: ThemeConfig.textMuted,
                                              ),
                                            ),
                                          ))
                                    : Container(
                                        color: ThemeConfig.surfaceContainer,
                                        child: const Icon(
                                          Icons.bedroom_parent_outlined,
                                          color: ThemeConfig.textMuted,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.room.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: ThemeConfig.textDark,
                                    ),
                                  ),
                                  if (subtitleParts.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitleParts.join(' • '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: ThemeConfig.textMuted,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Text(
                                    '${MoneyUtils.formatUsdCompact(widget.room.monthlyRent)}${lang.t('per_mo_short')}',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: ThemeConfig.primaryEmerald,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(status: widget.room.status),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Dates & Rental Duration card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 17,
                                  color: ThemeConfig.primaryEmerald,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  lang.t('dates_and_duration'),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              lang.t('move_in_date'),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: ThemeConfig.textMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: _pickMoveInDate,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 13,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: ThemeConfig.border),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        AppDateUtils.formatShortDate(_moveInDate),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: ThemeConfig.textDark,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.event_outlined,
                                      size: 18,
                                      color: ThemeConfig.textMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              lang.t('contract_duration'),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: ThemeConfig.textMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _DurationPill(
                                    label: lang.t('months_6'),
                                    selected: _durationMonths == 6,
                                    onTap: () =>
                                        setState(() => _durationMonths = 6),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _DurationPill(
                                    label: lang.t('months_12'),
                                    selected: _durationMonths == 12,
                                    onTap: () =>
                                        setState(() => _durationMonths = 12),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _DurationPill(
                                    label: lang.t('months_24'),
                                    selected: _durationMonths == 24,
                                    onTap: () =>
                                        setState(() => _durationMonths = 24),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    lang.t('occupants_count'),
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: _occupants > 1
                                      ? () => setState(() => _occupants--)
                                      : null,
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text(
                                  '$_occupants',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                IconButton(
                                  onPressed: _occupants < 4
                                      ? () => setState(() => _occupants++)
                                      : null,
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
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
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _noteController,
                              maxLines: 2,
                              decoration: InputDecoration(
                                labelText: lang.t('booking_note_optional'),
                                prefixIcon: const Icon(Icons.notes_rounded),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Payment Summary card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 17,
                                  color: ThemeConfig.primaryEmerald,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  lang.t('payment_summary'),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _SummaryRow(
                              label: lang.t('first_month_rent'),
                              value: MoneyUtils.formatUsd(firstMonthRent),
                            ),
                            const SizedBox(height: 8),
                            _SummaryRow(
                              label: lang.t('security_deposit_1mo'),
                              value: MoneyUtils.formatUsd(securityDeposit),
                            ),
                            const SizedBox(height: 8),
                            _SummaryRow(
                              label: lang.t('roomkh_service_fee'),
                              value: lang.t('free_label'),
                              valueColor: ThemeConfig.primaryEmerald,
                            ),
                            const Divider(height: 20, color: ThemeConfig.border),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    lang.t('total_due_label'),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: ThemeConfig.textDark,
                                    ),
                                  ),
                                ),
                                Text(
                                  MoneyUtils.formatUsd(totalDue),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Payment Method card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.account_balance_wallet_outlined,
                                  size: 17,
                                  color: ThemeConfig.primaryEmerald,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  lang.t('payment_method_label'),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _PaymentMethodTile(
                              icon: Icons.qr_code_2_rounded,
                              title: lang.t('pay_aba_khqr'),
                              subtitle: lang.t('pay_aba_khqr_desc'),
                              selected: _paymentMethod == 'ABA_KHQR',
                              onTap: () =>
                                  setState(() => _paymentMethod = 'ABA_KHQR'),
                            ),
                            const SizedBox(height: 10),
                            _PaymentMethodTile(
                              icon: Icons.payments_outlined,
                              title: lang.t('pay_direct_landlord'),
                              subtitle: lang.t('pay_direct_landlord_desc'),
                              selected: _paymentMethod == 'DIRECT_LANDLORD',
                              onTap: () => setState(
                                () => _paymentMethod = 'DIRECT_LANDLORD',
                              ),
                            ),
                          ],
                        ),
                      ),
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
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.t('total_label'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: ThemeConfig.textMuted,
                    ),
                  ),
                  Text(
                    MoneyUtils.formatUsd(totalDue),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomButton(
                  label: lang.t('confirm_booking_btn'),
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DurationPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DurationPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color:
              selected ? ThemeConfig.primaryEmerald : ThemeConfig.surfaceCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? ThemeConfig.primaryEmerald : ThemeConfig.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : ThemeConfig.textDark,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: ThemeConfig.textMuted,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: valueColor ?? ThemeConfig.textDark,
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.icon,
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? ThemeConfig.emeraldSoft : ThemeConfig.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? ThemeConfig.primaryEmerald : ThemeConfig.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected
                  ? ThemeConfig.primaryEmerald
                  : ThemeConfig.textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.textDark,
                    ),
                  ),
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
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected
                  ? ThemeConfig.primaryEmerald
                  : ThemeConfig.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
