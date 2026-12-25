/// Centralized named routes for RoomKH navigation.
class RouteConfig {
  RouteConfig._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify-otp';
  static const String resetPassword = '/reset-password';
  static const String changePassword = '/change-password';

  static const String userHome = '/user';
  static const String landlordHome = '/landlord';
  static const String adminHome = '/admin';

  // Slice 3: Renter discovery, details, reviews, report & favorites
  static const String roomDetails = '/user/room-details';
  static const String roomReviews = '/user/room-reviews';
  static const String reportRoom = '/user/report-room';
  static const String favoriteRooms = '/user/favorites';

  // Slice 4: Renter bookings, contracts, bills, notifications, support & upgrade
  static const String bookingRequest = '/user/booking-request';
  static const String cancelBooking = '/user/cancel-booking';
  static const String activeContract = '/user/active-contract';
  static const String monthlyBills = '/user/monthly-bills';
  static const String userNotifications = '/user/notifications';
  static const String supportDispute = '/user/support-dispute';
  static const String becomeLandlord = '/user/become-landlord';
  static const String editProfile = '/user/edit-profile';

  // Slice 5: Landlord portal
  static const String postRoom = '/landlord/post-room';
  static const String editRoom = '/landlord/edit-room';
  static const String landlordRoomDetails = '/landlord/room-details';
  static const String rejectBooking = '/landlord/reject-booking';
  static const String landlordContracts = '/landlord/contracts';
  static const String landlordContractManage = '/landlord/contract-manage';
  static const String recordBill = '/landlord/record-bill';
  static const String landlordNotifications = '/landlord/notifications';
  static const String landlordProfile = '/landlord/profile';

  // Slice 6: Admin operations console
  static const String adminAllRooms = '/admin/all-rooms';
  static const String adminPayments = '/admin/payments';
  static const String adminReportsAudit = '/admin/reports-audit';
  static const String adminPlatformSettings = '/admin/platform-settings';
  static const String adminProfile = '/admin/profile';

  // Slice 7: Direct messaging
  static const String messagesInbox = '/messages';
  static const String roomChat = '/messages/room-chat';
}
