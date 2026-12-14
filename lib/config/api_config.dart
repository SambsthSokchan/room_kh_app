/// Spring Boot REST API endpoint paths.
class ApiConfig {
  ApiConfig._();

  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';
  static const String changePassword = '/api/auth/change-password';
  static const String currentUser = '/api/users/me';

  static const String userDashboard = '/api/dashboard/user';
  static const String landlordDashboard = '/api/dashboard/landlord';
  static const String adminDashboard = '/api/dashboard/admin';

  // Slice 3: Public rooms, reviews, reports, and favorites
  static const String publicRooms = '/api/rooms/public';
  static String publicRoomDetails(int roomId) => '/api/rooms/public/$roomId';

  static String roomRatings(int roomId) => '/api/room-ratings/room/$roomId';
  static const String roomRatingsBase = '/api/room-ratings';
  static String deleteRoomRating(int ratingId) => '/api/room-ratings/$ratingId';

  static String roomComments(int roomId) => '/api/room-comments/room/$roomId';
  static const String roomCommentsBase = '/api/room-comments';
  static String deleteRoomComment(int commentId) =>
      '/api/room-comments/$commentId';

  static const String roomReports = '/api/room-reports';

  static const String favorites = '/api/favorites';
  static String favoriteByRoom(int roomId) => '/api/favorites/$roomId';

  // Slice 4: Renter bookings, contracts, payments, notifications, support & upgrade
  static const String bookings = '/api/bookings';
  static const String myBookings = '/api/bookings/my';
  static String cancelBooking(int bookingId) =>
      '/api/bookings/$bookingId/cancel';

  static const String myContracts = '/api/rental-contracts/me';

  static const String myPayments = '/api/payments/my';
  static String contractPayments(int contractId) =>
      '/api/payments/contract/$contractId';

  static const String myNotifications = '/api/notifications/me';
  static const String unreadNotificationCount =
      '/api/notifications/unread-count';
  static String markNotificationRead(int notificationId) =>
      '/api/notifications/$notificationId/read';

  static const String disputeReports = '/api/dispute-reports';
  static const String supportRequests = '/api/support-requests';
  static const String mySupportRequests = '/api/support-requests/me';

  static const String landlordUpgradeRequests = '/api/landlord-upgrade-requests';
  static const String myLandlordUpgradeRequests =
      '/api/landlord-upgrade-requests/me';

  // Slice 5: Landlord rooms, bookings, contracts & billing
  static const String rooms = '/api/rooms';
  static const String myRooms = '/api/rooms/my';
  static String updateRoom(int roomId) => '/api/rooms/$roomId';
  static String updateRoomStatus(int roomId) => '/api/rooms/$roomId/status';

  static const String landlordBookings = '/api/bookings/landlord';
  static String rejectBooking(int bookingId) =>
      '/api/bookings/$bookingId/reject';

  static const String contracts = '/api/rental-contracts';
  static const String landlordContracts = '/api/rental-contracts/landlord';
  static String renewContract(int contractId) =>
      '/api/rental-contracts/$contractId/renew';
  static String closeContract(int contractId) =>
      '/api/rental-contracts/$contractId/close';

  static const String payments = '/api/payments';
  static const String landlordPayments = '/api/payments/landlord';
  static String markPaymentPaid(int paymentId) =>
      '/api/payments/$paymentId/mark-paid';

  // Slice 6: Admin operations console
  static const String adminPendingRooms = '/api/admin/rooms/pending';
  static String moderateRoom(int roomId) => '/api/admin/rooms/$roomId/moderate';

  static const String pendingLandlordUpgrades =
      '/api/landlord-upgrade-requests/pending';
  static String reviewLandlordUpgrade(int requestId) =>
      '/api/landlord-upgrade-requests/$requestId/review';

  static String adminUserAction(int userId) =>
      '/api/admin/users/$userId/actions';
  static String adminUserAudit(int userId) => '/api/admin/users/$userId/audit';

  static const String adminBroadcasts = '/api/admin/broadcasts';

  static const String pendingRoomReports = '/api/room-reports/pending';
  static String reviewRoomReport(int id) => '/api/room-reports/$id/review';

  static const String pendingDisputeReports = '/api/dispute-reports/pending';
  static String reviewDisputeReport(int id) => '/api/dispute-reports/$id/review';

  static const String pendingSupportRequests = '/api/support-requests/pending';
  static String reviewSupportRequest(int id) =>
      '/api/support-requests/$id/review';

  // Optional oversight endpoints (404 fallback supported)
  static const String adminUsers = '/api/admin/users';
  static const String adminRooms = '/api/admin/rooms';
  static const String adminPayments = '/api/admin/payments';
  static const String adminActivityLogs = '/api/admin/activity-logs';
  static const String adminReportsGenerate = '/api/reports/generate';

  // Slice 7: Direct messaging (with 404 local fallback)
  static const String messageConversations = '/api/messages/conversations';
  static String roomMessages(int roomId) => '/api/messages/room/$roomId';
  static const String sendMessage = '/api/messages';
}
