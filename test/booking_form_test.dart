import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/booking_form_page.dart';
import 'package:lesson_08_widgets/room_list_page.dart';

void main() {
  Future<void> openBookingForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
    await tester.pumpAndSettle();
  }

  testWidgets('AC1: Empty form displays all validation errors', (
    WidgetTester tester,
  ) async {
    await openBookingForm(tester);

    await tester.ensureVisible(find.text('Reserve a Room'));
    await tester.tap(find.text('Reserve a Room'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Please select a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets('AC2: Invalid phone number displays validation error', (
    WidgetTester tester,
  ) async {
    await openBookingForm(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest Name'),
      'Aisyah',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '123456789',
    );

    await tester.ensureVisible(find.text('Reserve a Room'));
    await tester.tap(find.text('Reserve a Room'));
    await tester.pumpAndSettle();

    expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
  });

  testWidgets('AC3: Short guest name displays validation error', (
    WidgetTester tester,
  ) async {
    await openBookingForm(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest Name'),
      'Al',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '0123456789',
    );

    await tester.ensureVisible(find.text('Reserve a Room'));
    await tester.tap(find.text('Reserve a Room'));
    await tester.pumpAndSettle();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);
  });

  testWidgets('AC4: Valid details navigate to Choose Your Room', (
    WidgetTester tester,
  ) async {
    await openBookingForm(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest Name'),
      'Aisyah',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '0123456789',
    );

    final datePicker = find.ancestor(
      of: find.text('Select your check-in date'),
      matching: find.byType(InkWell),
    );

    await tester.ensureVisible(datePicker);
    await tester.tap(datePicker);
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
await tester.pumpAndSettle();

final checkoutDatePicker = find.ancestor(
  of: find.text('Select your checkout date'),
  matching: find.byType(InkWell),
);

await tester.ensureVisible(checkoutDatePicker);
await tester.tap(checkoutDatePicker);
await tester.pumpAndSettle();

await tester.tap(find.text('OK'));
await tester.pumpAndSettle();

    final policy = find.text('I accept the hotel policy');
    await tester.ensureVisible(policy);
    await tester.tap(policy);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Reserve a Room'));
    await tester.tap(find.text('Reserve a Room'));
    await tester.pumpAndSettle();

    expect(find.byType(RoomListPage), findsOneWidget);
    expect(find.text('Choose Your Room'), findsOneWidget);
  });
  testWidgets('AC5: Name error disappears after entering valid name', (
    WidgetTester tester,
  ) async {
    await openBookingForm(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest Name'),
      'Al',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '0123456789',
    );

    await tester.ensureVisible(find.text('Reserve a Room'));
    await tester.tap(find.text('Reserve a Room'));
    await tester.pumpAndSettle();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest Name'),
      'Aisyah',
    );
    await tester.pumpAndSettle();

    expect(find.text('Name must have at least 3 characters'), findsNothing);
  });
}

