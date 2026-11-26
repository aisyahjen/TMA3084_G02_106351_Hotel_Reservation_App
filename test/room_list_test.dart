import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/room_list_page.dart';
import 'package:lesson_08_widgets/room_type.dart';

void main() {
  Widget createRoomListPage() {
    return MaterialApp(
      home: RoomListPage(
        guestName: 'Aisyah',
        phone: '0123456789',
        checkInDate: DateTime(2026, 12, 1),
        guestCount: 2,
        roomType: RoomType.standard,
        breakfastIncluded: true,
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

  testWidgets('Selecting a room displays confirmation message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createRoomListPage());

    await tester.tap(find.text('Garden View Room'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select This Room'));
    await tester.pump();

    expect(
      find.text('Garden View Room selected for Aisyah'),
      findsOneWidget,
    );
  });
}
