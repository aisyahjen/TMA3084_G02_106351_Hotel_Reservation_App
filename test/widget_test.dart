import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/booking_form_page.dart';

void main() {
  testWidgets('Hotel Reservation App displays the booking form', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));

    expect(find.text('StayEase Reservations'), findsOneWidget);
    expect(find.text('Guest Information'), findsOneWidget);
    expect(find.text('Reserve a Room'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
