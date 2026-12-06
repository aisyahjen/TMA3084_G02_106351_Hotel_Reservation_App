import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/room_list_page.dart';
import 'package:lesson_08_widgets/room_type.dart';

void main() {
  Widget createRoomListPage({bool breakfastIncluded = true}) {
    return MaterialApp(
      home: RoomListPage(
        guestName: 'Aisyah',
        phone: '0123456789',
        checkInDate: DateTime(2026, 12, 1),
        checkOutDate: DateTime(2026, 12, 3),
        guestCount: 2,
        roomType: RoomType.standard,
        breakfastIncluded: breakfastIncluded,
      ),
    );
  }

  testWidgets('Room list displays available rooms', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createRoomListPage());

    expect(find.text('Choose Your Room'), findsOneWidget);
    expect(find.text('Garden View Room'), findsOneWidget);
    expect(find.text('Ocean Breeze Room'), findsOneWidget);
    expect(find.text('Royal Suite'), findsOneWidget);
  });

  testWidgets('Reservation summary displays guest information', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createRoomListPage());

    expect(find.text('Reservation Summary'), findsOneWidget);
    expect(find.text('Guest: Aisyah'), findsOneWidget);
    expect(find.text('Phone: 0123456789'), findsOneWidget);
    expect(find.text('Check-in: 1/12/2026'), findsOneWidget);
    expect(find.text('Checkout: 3/12/2026'), findsOneWidget);
    expect(find.text('Guests: 2'), findsOneWidget);
    expect(find.text('Breakfast: Included'), findsOneWidget);
  });

  testWidgets('Room list displays the correct room prices', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createRoomListPage());

    expect(find.text('RM 180 / night'), findsOneWidget);
    expect(find.text('RM 250 / night'), findsOneWidget);
    expect(find.text('RM 420 / night'), findsOneWidget);
  });

  testWidgets('Selecting a room displays its selection button', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(createRoomListPage());

    await tester.tap(find.text('Garden View Room'));
    await tester.pumpAndSettle();

    expect(find.text('Select This Room'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Room expansion displays its description', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(createRoomListPage());

    await tester.tap(find.text('Ocean Breeze Room'));
    await tester.pumpAndSettle();

    expect(
      find.text('Enjoy a relaxing stay with a beautiful sea view.'),
      findsOneWidget,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Reservation summary shows breakfast is not included', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createRoomListPage(breakfastIncluded: false));

    expect(find.text('Breakfast: Not included'), findsOneWidget);
  });
}
