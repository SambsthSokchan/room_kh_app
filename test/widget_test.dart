import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:roomkh_app/main.dart';
import 'package:roomkh_app/models/room_model.dart';
import 'package:roomkh_app/providers/language_provider.dart';
import 'package:roomkh_app/utils/constants.dart';

void main() {
  testWidgets('RoomKhApp renders splash screen with EN/KH toggle',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final languageProvider = LanguageProvider();

    await tester.pumpWidget(RoomKhApp(languageProvider: languageProvider));
    expect(find.text('RoomKH'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('KH'), findsOneWidget);
  });

  test('LanguageProvider switches between English and Khmer', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = LanguageProvider();

    expect(provider.isKhmer, isFalse);
    expect(provider.t('sign_in'), 'Sign In');

    await provider.setLanguage(AppConstants.khmerCode);
    expect(provider.isKhmer, isTrue);
    expect(provider.t('sign_in'), 'ចូលគណនី');
  });

  test('RoomModel.fromJson parses photos and facilities cleanly', () {
    final room = RoomModel.fromJson({
      'roomId': 12,
      'title': 'Studio Near RUPP',
      'monthlyRent': 95,
      'district': 'Toul Kork',
      'nearbyUniversity': 'RUPP',
      'averageRating': 4.8,
      'ratingCount': 5,
      'photos': [
        {'photoId': 1, 'photoUrl': 'https://example.com/1.jpg', 'isPrimary': false},
        {'photoId': 2, 'photoUrl': 'https://example.com/2.jpg', 'isPrimary': true},
      ],
      'facilities': ['Wi-Fi', 'AC'],
    });

    expect(room.roomId, 12);
    expect(room.primaryPhotoUrl, 'https://example.com/2.jpg');
    expect(room.facilities.length, 2);
    expect(room.averageRating, 4.8);
  });
}
