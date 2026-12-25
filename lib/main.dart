import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/route_config.dart';
import 'config/theme_config.dart';
import 'models/booking_model.dart';
import 'models/rental_contract_model.dart';
import 'models/room_model.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/landlord_provider.dart';
import 'providers/language_provider.dart';
import 'providers/message_provider.dart';
import 'providers/renter_tenancy_provider.dart';
import 'providers/room_provider.dart';
import 'screens/admin/admin_all_rooms_screen.dart';
import 'screens/admin/admin_main_shell.dart';
import 'screens/admin/admin_oversight_screens.dart';
import 'screens/auth/change_password_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/verify_otp_screen.dart';
import 'screens/landlord/edit_room_screen.dart';
import 'screens/landlord/landlord_contracts_list_screen.dart';
import 'screens/landlord/landlord_main_shell.dart';
import 'screens/landlord/landlord_profile_screen.dart';
import 'screens/landlord/landlord_room_details_screen.dart';
import 'screens/landlord/post_room_screen.dart';
import 'screens/landlord/record_monthly_bill_screen.dart';
import 'screens/landlord/reject_booking_screen.dart';
import 'screens/shared/messages_inbox_screen.dart';
import 'screens/shared/room_chat_screen.dart';
import 'screens/user/active_rental_contract_screen.dart';
import 'screens/user/become_landlord_screen.dart';
import 'screens/user/booking_request_screen.dart';
import 'screens/user/cancel_booking_screen.dart';
import 'screens/user/edit_profile_screen.dart';
import 'screens/user/favorite_room_screen.dart';
import 'screens/user/report_room_screen.dart';
import 'screens/user/room_reviews_screen.dart';
import 'screens/user/support_dispute_screen.dart';
import 'screens/user/user_main_shell.dart';
import 'screens/user/user_monthly_bills_screen.dart';
import 'screens/user/user_notification_screen.dart';
import 'screens/user/user_room_details_screen.dart';
import 'services/admin_service.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/booking_service.dart';
import 'services/contract_service.dart';
import 'services/dashboard_service.dart';
import 'services/favorite_service.dart';
import 'services/landlord_service.dart';
import 'services/landlord_upgrade_service.dart';
import 'services/message_service.dart';
import 'services/notification_service.dart';
import 'services/payment_service.dart';
import 'services/report_service.dart';
import 'services/review_service.dart';
import 'services/room_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Fall back to platform defaults in AppConfig if .env is unavailable.
  }

  final languageProvider = LanguageProvider();
  await languageProvider.loadSavedLanguage();

  runApp(RoomKhApp(languageProvider: languageProvider));
}

/// Root widget wiring dependency providers, bilingual Material 3 theme, and routes.
class RoomKhApp extends StatelessWidget {
  final LanguageProvider? languageProvider;

  const RoomKhApp({super.key, this.languageProvider});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    final authService = AuthService(apiService: apiService);
    final dashboardService = DashboardService(apiService: apiService);
    final roomService = RoomService(apiService: apiService);
    final reviewService = ReviewService(apiService: apiService);
    final favoriteService = FavoriteService(apiService: apiService);
    final reportService = ReportService(apiService: apiService);
    final bookingService = BookingService(apiService: apiService);
    final contractService = ContractService(apiService: apiService);
    final paymentService = PaymentService(apiService: apiService);
    final notificationService = NotificationService(apiService: apiService);
    final upgradeService = LandlordUpgradeService(apiService: apiService);
    final landlordService = LandlordService(apiService: apiService);
    final adminService = AdminService(apiService: apiService);
    final messageService = MessageService(apiService: apiService);

    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        Provider<AuthService>.value(value: authService),
        Provider<DashboardService>.value(value: dashboardService),
        Provider<RoomService>.value(value: roomService),
        Provider<ReviewService>.value(value: reviewService),
        Provider<FavoriteService>.value(value: favoriteService),
        Provider<ReportService>.value(value: reportService),
        Provider<BookingService>.value(value: bookingService),
        Provider<ContractService>.value(value: contractService),
        Provider<PaymentService>.value(value: paymentService),
        Provider<NotificationService>.value(value: notificationService),
        Provider<LandlordUpgradeService>.value(value: upgradeService),
        Provider<LandlordService>.value(value: landlordService),
        Provider<AdminService>.value(value: adminService),
        Provider<MessageService>.value(value: messageService),
        ChangeNotifierProvider<LanguageProvider>.value(
          value: languageProvider ?? LanguageProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authService: authService),
        ),
        ChangeNotifierProvider<RoomProvider>(
          create: (_) => RoomProvider(roomService: roomService),
        ),
        ChangeNotifierProvider<FavoriteProvider>(
          create: (_) => FavoriteProvider(
            favoriteService: favoriteService,
            roomService: roomService,
          ),
        ),
        ChangeNotifierProvider<RenterTenancyProvider>(
          create: (_) => RenterTenancyProvider(
            bookingService: bookingService,
            contractService: contractService,
            paymentService: paymentService,
            notificationService: notificationService,
            reportService: reportService,
            upgradeService: upgradeService,
          ),
        ),
        ChangeNotifierProvider<LandlordProvider>(
          create: (_) => LandlordProvider(
            dashboardService: dashboardService,
            landlordService: landlordService,
          ),
        ),
        ChangeNotifierProvider<AdminProvider>(
          create: (_) => AdminProvider(
            dashboardService: dashboardService,
            adminService: adminService,
          ),
        ),
        ChangeNotifierProvider<MessageProvider>(
          create: (_) => MessageProvider(messageService: messageService),
        ),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, lang, _) {
          return MaterialApp(
            title: 'RoomKH',
            debugShowCheckedModeBanner: false,
            scrollBehavior: const _NoStretchScrollBehavior(),
            theme: ThemeConfig.buildLightTheme(isKhmer: lang.isKhmer),
            initialRoute: RouteConfig.splash,
            routes: {
              RouteConfig.splash: (_) => const SplashScreen(),
              RouteConfig.login: (_) => const LoginScreen(),
              RouteConfig.register: (_) => const RegisterScreen(),
              RouteConfig.forgotPassword: (_) => const ForgotPasswordScreen(),
              RouteConfig.changePassword: (_) => const ChangePasswordScreen(),
              RouteConfig.userHome: (_) => const UserMainShell(),
              RouteConfig.landlordHome: (_) => const LandlordMainShell(),
              RouteConfig.adminHome: (_) => const AdminMainShell(),
              RouteConfig.favoriteRooms: (_) => const FavoriteRoomScreen(),
              RouteConfig.activeContract: (_) =>
                  const ActiveRentalContractScreen(),
              RouteConfig.monthlyBills: (_) => const UserMonthlyBillsScreen(),
              RouteConfig.userNotifications: (_) =>
                  const UserNotificationScreen(),
              RouteConfig.supportDispute: (_) => const SupportDisputeScreen(),
              RouteConfig.becomeLandlord: (_) => const BecomeLandlordScreen(),
              RouteConfig.editProfile: (_) => const EditProfileScreen(),
              RouteConfig.postRoom: (_) => const PostRoomScreen(),
              RouteConfig.landlordContracts: (_) =>
                  const LandlordContractsListScreen(),
              RouteConfig.landlordNotifications: (_) =>
                  const UserNotificationScreen(),
              RouteConfig.landlordProfile: (_) => const LandlordProfileScreen(),
              RouteConfig.adminAllRooms: (_) => const AdminAllRoomsScreen(),
              RouteConfig.adminPayments: (_) =>
                  const AdminPaymentOversightScreen(),
              RouteConfig.adminReportsAudit: (_) =>
                  const AdminReportsAuditScreen(),
              RouteConfig.adminPlatformSettings: (_) =>
                  const AdminPlatformSettingsScreen(),
              RouteConfig.adminProfile: (_) => const AdminProfileScreen(),
              RouteConfig.messagesInbox: (_) => const MessagesInboxScreen(),
            },
            onGenerateRoute: (settings) {
              final args = settings.arguments;
              if (settings.name == RouteConfig.verifyOtp) {
                return MaterialPageRoute<void>(
                  builder: (_) => VerifyOtpScreen(
                    email: args is String ? args : null,
                  ),
                );
              }
              if (settings.name == RouteConfig.resetPassword) {
                return MaterialPageRoute<void>(
                  builder: (_) => ResetPasswordScreen(
                    otpCode: args is String ? args : null,
                  ),
                );
              }
              if (settings.name == RouteConfig.roomChat &&
                  args is RoomChatArgs) {
                return MaterialPageRoute<void>(
                  builder: (_) => RoomChatScreen(args: args),
                );
              }
              if (settings.name == RouteConfig.roomDetails &&
                  args is RoomModel) {
                return MaterialPageRoute<void>(
                  builder: (_) => UserRoomDetailsScreen(initialRoom: args),
                );
              }
              if (settings.name == RouteConfig.roomReviews &&
                  args is RoomModel) {
                return MaterialPageRoute<void>(
                  builder: (_) => RoomReviewsScreen(room: args),
                );
              }
              if (settings.name == RouteConfig.reportRoom &&
                  args is RoomModel) {
                return MaterialPageRoute<void>(
                  builder: (_) => ReportRoomScreen(room: args),
                );
              }
              if (settings.name == RouteConfig.bookingRequest &&
                  args is RoomModel) {
                return MaterialPageRoute<bool?>(
                  builder: (_) => BookingRequestScreen(room: args),
                );
              }
              if (settings.name == RouteConfig.cancelBooking &&
                  args is BookingModel) {
                return MaterialPageRoute<bool?>(
                  builder: (_) => CancelBookingScreen(booking: args),
                );
              }
              if (settings.name == RouteConfig.landlordRoomDetails &&
                  args is RoomModel) {
                return MaterialPageRoute<void>(
                  builder: (_) => LandlordRoomDetailsScreen(room: args),
                );
              }
              if (settings.name == RouteConfig.editRoom && args is RoomModel) {
                return MaterialPageRoute<bool?>(
                  builder: (_) => EditRoomScreen(room: args),
                );
              }
              if (settings.name == RouteConfig.rejectBooking &&
                  args is BookingModel) {
                return MaterialPageRoute<bool?>(
                  builder: (_) => RejectBookingScreen(booking: args),
                );
              }
              if (settings.name == RouteConfig.landlordContractManage &&
                  args is RentalContractModel) {
                return MaterialPageRoute<bool?>(
                  builder: (_) => LandlordContractManageScreen(contract: args),
                );
              }
              if (settings.name == RouteConfig.recordBill) {
                return MaterialPageRoute<bool?>(
                  builder: (_) => RecordMonthlyBillScreen(
                    initialContract: args is RentalContractModel ? args : null,
                  ),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}

/// Disables the Material 3 vertical stretch overscroll effect across the app.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
