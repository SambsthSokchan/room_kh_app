/// Supported RoomKH user roles returned by Spring Boot.
enum UserRole {
  renter,
  landlord,
  admin;

  static UserRole fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'LANDLORD':
        return UserRole.landlord;
      case 'ADMIN':
        return UserRole.admin;
      case 'RENTER':
      default:
        return UserRole.renter;
    }
  }

  String get apiValue {
    switch (this) {
      case UserRole.renter:
        return 'RENTER';
      case UserRole.landlord:
        return 'LANDLORD';
      case UserRole.admin:
        return 'ADMIN';
    }
  }
}

/// Renter segment options supported by `POST /api/auth/register`.
enum UserSegment {
  student,
  worker,
  other;

  static UserSegment fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'STUDENT':
        return UserSegment.student;
      case 'WORKER':
        return UserSegment.worker;
      case 'OTHER':
      default:
        return UserSegment.other;
    }
  }

  String get apiValue {
    switch (this) {
      case UserSegment.student:
        return 'STUDENT';
      case UserSegment.worker:
        return 'WORKER';
      case UserSegment.other:
        return 'OTHER';
    }
  }

  String get label {
    switch (this) {
      case UserSegment.student:
        return 'Student';
      case UserSegment.worker:
        return 'Worker';
      case UserSegment.other:
        return 'Other';
    }
  }
}

int _asInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

double _asDouble(dynamic value, [double fallback = 0.0]) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

/// User model matching Spring Boot `UserResponseDTO`.
class UserModel {
  final int userId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final UserRole role;
  final UserSegment userSegment;
  final String language;
  final String status;
  final DateTime? createdAt;

  const UserModel({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.userSegment,
    required this.language,
    required this.status,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: _asInt(json['userId']),
      fullName: (json['fullName'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      phoneNumber: (json['phoneNumber'] ?? '') as String,
      role: UserRole.fromString(json['role'] as String?),
      userSegment: UserSegment.fromString(json['userSegment'] as String?),
      language: (json['language'] ?? 'ENGLISH') as String,
      status: (json['status'] ?? 'ACTIVE') as String,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'fullName': fullName,
        'email': email,
        'phoneNumber': phoneNumber,
        'role': role.apiValue,
        'userSegment': userSegment.apiValue,
        'language': language,
        'status': status,
        'createdAt': createdAt?.toIso8601String(),
      };
}

/// Login payload returned inside `ApiResponseDTO.data` from `POST /api/auth/login`.
class AuthLoginResponse {
  final String accessToken;
  final String tokenType;
  final UserModel user;

  const AuthLoginResponse({
    required this.accessToken,
    required this.tokenType,
    required this.user,
  });

  factory AuthLoginResponse.fromJson(Map<String, dynamic> json) {
    return AuthLoginResponse(
      accessToken: (json['accessToken'] ?? '') as String,
      tokenType: (json['tokenType'] ?? 'Bearer') as String,
      user: UserModel.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

/// Response DTO for `GET /api/dashboard/user`.
class UserDashboardData {
  final int userId;
  final String fullName;
  final String email;
  final UserRole role;
  final UserSegment userSegment;
  final int activeContracts;
  final int pendingBookings;
  final int totalBookings;
  final int unpaidBillsCount;
  final double totalDueAmount;
  final double totalPaidAmount;
  final int unreadNotificationsCount;
  final int submittedRatingsCount;
  final int submittedSupportRequestsCount;

  const UserDashboardData({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
    required this.userSegment,
    required this.activeContracts,
    required this.pendingBookings,
    required this.totalBookings,
    required this.unpaidBillsCount,
    required this.totalDueAmount,
    required this.totalPaidAmount,
    required this.unreadNotificationsCount,
    required this.submittedRatingsCount,
    required this.submittedSupportRequestsCount,
  });

  factory UserDashboardData.fromJson(Map<String, dynamic> json) {
    return UserDashboardData(
      userId: _asInt(json['userId']),
      fullName: (json['fullName'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      role: UserRole.fromString(json['role'] as String?),
      userSegment: UserSegment.fromString(json['userSegment'] as String?),
      activeContracts: _asInt(json['activeContracts']),
      pendingBookings: _asInt(json['pendingBookings']),
      totalBookings: _asInt(json['totalBookings']),
      unpaidBillsCount: _asInt(json['unpaidBillsCount']),
      totalDueAmount: _asDouble(json['totalDueAmount']),
      totalPaidAmount: _asDouble(json['totalPaidAmount']),
      unreadNotificationsCount: _asInt(json['unreadNotificationsCount']),
      submittedRatingsCount: _asInt(json['submittedRatingsCount']),
      submittedSupportRequestsCount:
          _asInt(json['submittedSupportRequestsCount']),
    );
  }
}

/// Response DTO for `GET /api/dashboard/landlord`.
class LandlordDashboardData {
  final int landlordProfileId;
  final String businessName;
  final int totalRooms;
  final int vacantRooms;
  final int occupiedRooms;
  final int pendingModerationRooms;
  final int approvedRooms;
  final int pendingBookings;
  final int activeContracts;
  final double totalPaidRevenue;
  final double totalUnpaidAmount;
  final int unpaidBillsCount;

  const LandlordDashboardData({
    required this.landlordProfileId,
    required this.businessName,
    required this.totalRooms,
    required this.vacantRooms,
    required this.occupiedRooms,
    required this.pendingModerationRooms,
    required this.approvedRooms,
    required this.pendingBookings,
    required this.activeContracts,
    required this.totalPaidRevenue,
    required this.totalUnpaidAmount,
    required this.unpaidBillsCount,
  });

  factory LandlordDashboardData.fromJson(Map<String, dynamic> json) {
    return LandlordDashboardData(
      landlordProfileId: _asInt(json['landlordProfileId']),
      businessName: (json['businessName'] ?? 'My Property') as String,
      totalRooms: _asInt(json['totalRooms']),
      vacantRooms: _asInt(json['vacantRooms']),
      occupiedRooms: _asInt(json['occupiedRooms']),
      pendingModerationRooms: _asInt(json['pendingModerationRooms']),
      approvedRooms: _asInt(json['approvedRooms']),
      pendingBookings: _asInt(json['pendingBookings']),
      activeContracts: _asInt(json['activeContracts']),
      totalPaidRevenue: _asDouble(json['totalPaidRevenue']),
      totalUnpaidAmount: _asDouble(json['totalUnpaidAmount']),
      unpaidBillsCount: _asInt(json['unpaidBillsCount']),
    );
  }
}

/// Response DTO for `GET /api/dashboard/admin`.
class AdminDashboardData {
  final int totalUsers;
  final int activeUsers;
  final int suspendedOrBlockedUsers;
  final int activeRenters;
  final int activeLandlords;
  final int activeStudents;
  final int activeWorkers;
  final int totalRooms;
  final int pendingModerationRooms;
  final int approvedVacantRooms;
  final int approvedOccupiedRooms;
  final int pendingBookings;
  final int activeContracts;
  final double totalPaidRevenue;
  final double totalUnpaidAmount;
  final int unpaidBillsCount;
  final int pendingLandlordRequests;
  final int pendingRoomReports;
  final int pendingDisputeReports;
  final int pendingSupportRequests;

  const AdminDashboardData({
    required this.totalUsers,
    required this.activeUsers,
    required this.suspendedOrBlockedUsers,
    required this.activeRenters,
    required this.activeLandlords,
    required this.activeStudents,
    required this.activeWorkers,
    required this.totalRooms,
    required this.pendingModerationRooms,
    required this.approvedVacantRooms,
    required this.approvedOccupiedRooms,
    required this.pendingBookings,
    required this.activeContracts,
    required this.totalPaidRevenue,
    required this.totalUnpaidAmount,
    required this.unpaidBillsCount,
    required this.pendingLandlordRequests,
    required this.pendingRoomReports,
    required this.pendingDisputeReports,
    required this.pendingSupportRequests,
  });

  factory AdminDashboardData.fromJson(Map<String, dynamic> json) {
    return AdminDashboardData(
      totalUsers: _asInt(json['totalUsers']),
      activeUsers: _asInt(json['activeUsers']),
      suspendedOrBlockedUsers: _asInt(json['suspendedOrBlockedUsers']),
      activeRenters: _asInt(json['activeRenters']),
      activeLandlords: _asInt(json['activeLandlords']),
      activeStudents: _asInt(json['activeStudents']),
      activeWorkers: _asInt(json['activeWorkers']),
      totalRooms: _asInt(json['totalRooms']),
      pendingModerationRooms: _asInt(json['pendingModerationRooms']),
      approvedVacantRooms: _asInt(json['approvedVacantRooms']),
      approvedOccupiedRooms: _asInt(json['approvedOccupiedRooms']),
      pendingBookings: _asInt(json['pendingBookings']),
      activeContracts: _asInt(json['activeContracts']),
      totalPaidRevenue: _asDouble(json['totalPaidRevenue']),
      totalUnpaidAmount: _asDouble(json['totalUnpaidAmount']),
      unpaidBillsCount: _asInt(json['unpaidBillsCount']),
      pendingLandlordRequests: _asInt(json['pendingLandlordRequests']),
      pendingRoomReports: _asInt(json['pendingRoomReports']),
      pendingDisputeReports: _asInt(json['pendingDisputeReports']),
      pendingSupportRequests: _asInt(json['pendingSupportRequests']),
    );
  }
}
