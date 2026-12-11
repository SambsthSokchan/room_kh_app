# RoomKH Flutter App Rules (`roomkh_app`)

## Stack & Architecture
- Flutter Material 3 light theme matching Google Stitch:
  - Primary Emerald: `#176A58`
  - Background: `#F8FAFC`
  - Surface Card: `#FFFFFF` (14px radius)
  - Surface Container: `#EFF1F3`
  - Warning / Amber Container: `#A76A00` / `#FFEEDE`
  - Text Dark / Muted: `#0F172A` / `#64748B`
  - Border: `#E2E8F0`
- Packages: `http`, `provider`, `shared_preferences`, `flutter_dotenv`, `intl`, `cached_network_image`, `image_picker`.
- Folder structure inside `lib/`: `config/`, `models/`, `services/`, `providers/`, `screens/auth/`, `screens/user/`, `screens/landlord/`, `screens/admin/`, `widgets/`, `utils/`.

## Live Spring Boot API Contract
- Base URL loaded from `.env` (`API_BASE_URL`), defaulting to `http://10.0.2.2:8080` on Android and `http://localhost:8080` on Web/iOS.
- All responses are wrapped in `ApiResponseDTO`: `{ "success": true, "message": "...", "data": ... }`. Unwrap `data` on 2xx responses and throw a typed `ApiException(message, statusCode, fieldErrors)` on errors.
- Attach `Authorization: Bearer <token>` on authenticated requests.

## Exact Slice 1 Endpoints & DTO Fields
- `POST /api/auth/register` (Public):
  - Request: `fullName`, `email`, `phoneNumber`, `password`, `confirmPassword`, `userSegment` (`STUDENT` | `WORKER` | `OTHER`), `language` (`KHMER` | `ENGLISH`), plus `university`, `faculty`, `studyYear` (for `STUDENT`) or `workplace`, `occupation`, `jobPosition` (for `WORKER`).
- `POST /api/auth/login` (Public):
  - Request: `email`, `password`.
  - Response `data`: `{ accessToken, tokenType, user: { userId, fullName, email, phoneNumber, role, userSegment, language, status, createdAt } }`.
  - Roles: `RENTER`, `LANDLORD`, `ADMIN`.
- `GET /api/users/me` (Bearer JWT): returns `UserResponseDTO`.
- `GET /api/dashboard/user` (`RENTER`): `userId`, `fullName`, `email`, `role`, `userSegment`, `activeContracts`, `pendingBookings`, `totalBookings`, `unpaidBillsCount`, `totalDueAmount`, `totalPaidAmount`, `unreadNotificationsCount`, `submittedRatingsCount`, `submittedSupportRequestsCount`.
- `GET /api/dashboard/landlord` (`LANDLORD`): `landlordProfileId`, `businessName`, `totalRooms`, `vacantRooms`, `occupiedRooms`, `pendingModerationRooms`, `approvedRooms`, `pendingBookings`, `activeContracts`, `totalPaidRevenue`, `totalUnpaidAmount`, `unpaidBillsCount`.
- `GET /api/dashboard/admin` (`ADMIN`): `totalUsers`, `activeUsers`, `suspendedOrBlockedUsers`, `activeRenters`, `activeLandlords`, `activeStudents`, `activeWorkers`, `totalRooms`, `pendingModerationRooms`, `approvedVacantRooms`, `approvedOccupiedRooms`, `pendingBookings`, `activeContracts`, `totalPaidRevenue`, `totalUnpaidAmount`, `unpaidBillsCount`, `pendingLandlordRequests`, `pendingRoomReports`, `pendingDisputeReports`, `pendingSupportRequests`.

## Quality Rules
- Build only the requested slice. Never generate empty placeholder files for future slices.
- Run `flutter analyze` after edits and fix all errors/warnings.
