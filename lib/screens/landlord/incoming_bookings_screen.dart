import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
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
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Landlord Bookings tab with Reject and Approve & Create Contract sheet.
class IncomingBookingsScreen extends StatefulWidget {
  const IncomingBookingsScreen({super.key});

  @override
  State<IncomingBookingsScreen> createState() => _IncomingBookingsScreenState();
}

class _IncomingBookingsScreenState extends State<IncomingBookingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<LandlordProvider>().loadBookingsAndContracts(token);
  }

  Future<void> _openCreateContractSheet(BookingModel booking) async {
    final lang = context.read<LanguageProvider>();
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    DateTime startDate = booking.moveInDate ?? DateTime.now();
    DateTime endDate = startDate.add(const Duration(days: 180));
    final depositCtrl = TextEditingController(
      text: booking.monthlyRent.toStringAsFixed(0),
    );
    final dueDayCtrl = TextEditingController(text: '5');
    final termsCtrl = TextEditingController();
    bool submitting = false;
    String? sheetError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ThemeConfig.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    lang.t('approve_create_contract'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(lang.t('start_date')),
                    subtitle: Text(AppDateUtils.formatShortDate(startDate)),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: startDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) setSheetState(() => startDate = picked);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(lang.t('end_date')),
                    subtitle: Text(AppDateUtils.formatShortDate(endDate)),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: endDate,
                        firstDate: startDate,
                        lastDate: DateTime(2032),
                      );
                      if (picked != null) setSheetState(() => endDate = picked);
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: depositCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: lang.t('security_deposit'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: dueDayCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: lang.t('due_day_label'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: termsCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: lang.t('contract_terms'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (sheetError != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ThemeConfig.errorRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: ThemeConfig.errorRed.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        sheetError!,
                        style: const TextStyle(
                          color: ThemeConfig.errorRed,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  CustomButton(
                    label: lang.t('create_contract'),
                    isLoading: submitting,
                    onPressed: () async {
                      setSheetState(() {
                        submitting = true;
                        sheetError = null;
                      });
                      try {
                        final dueDay = (int.tryParse(dueDayCtrl.text) ?? 5)
                            .clamp(1, 28);
                        await context.read<LandlordService>().createContract(
                              token: token,
                              bookingId: booking.bookingId,
                              startDate: startDate,
                              endDate: endDate,
                              depositAmount:
                                  double.tryParse(depositCtrl.text) ?? 0,
                              paymentDueDay: dueDay,
                              terms: termsCtrl.text,
                            );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(lang.t('contract_created')),
                            backgroundColor: ThemeConfig.primaryEmerald,
                          ),
                        );
                        await _refresh();
                      } on ApiException catch (e) {
                        if (ctx.mounted) {
                          setSheetState(() {
                            submitting = false;
                            sheetError = e.message;
                          });
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          setSheetState(() {
                            submitting = false;
                            sheetError = 'Unexpected error: $e';
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<LandlordProvider>();

    if (provider.isLoading && provider.bookings.isEmpty) {
      return LoadingWidget(message: lang.t('loading'));
    }
    if (provider.error != null && provider.bookings.isEmpty) {
      return ErrorStateWidget(
        title: lang.t('unable_to_load_dashboard'),
        message: provider.error!,
        retryLabel: lang.t('retry'),
        onRetry: _refresh,
      );
    }
    if (provider.bookings.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.event_available_outlined,
        title: lang.t('no_bookings_yet'),
        message: lang.t('booking_requests_desc'),
      );
    }

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.bookings.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                lang.t('bookings'),
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: ThemeConfig.textDark,
                ),
              ),
            );
          }

          final b = provider.bookings[index - 1];
          final isPending = b.status.toUpperCase() == 'PENDING';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            b.roomTitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                        ),
                        StatusBadge(status: b.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${b.roomTitle} • ${MoneyUtils.formatUsdCompact(b.monthlyRent)}${lang.t('per_mo_short')}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ThemeConfig.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang.t('move_in_date'),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: ThemeConfig.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      AppDateUtils.formatShortDate(b.moveInDate),
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: ThemeConfig.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang.t('occupants_count'),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: ThemeConfig.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${b.occupantCount}',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: ThemeConfig.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (b.contactPhone.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lang.t('contact_phone'),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: ThemeConfig.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    b.contactPhone,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: ThemeConfig.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (isPending) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                await Navigator.of(context).pushNamed(
                                  RouteConfig.rejectBooking,
                                  arguments: b,
                                );
                                _refresh();
                              },
                              child: Text(lang.t('reject_booking')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: FilledButton(
                              onPressed: () => _openCreateContractSheet(b),
                              child: Text(lang.t('approve_create_contract')),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
