
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:lesson_08_widgets/map_page.dart';

class MockGeolocatorPlatform extends GeolocatorPlatform {
  bool serviceEnabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission requestedPermission = LocationPermission.whileInUse;

  Position position = Position(
    longitude: 110.42890,
    latitude: 1.46847,
    timestamp: DateTime.now(),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  @override
  Future<bool> isLocationServiceEnabled() async {
    return serviceEnabled;
  }

  @override
  Future<LocationPermission> checkPermission() async {
    return permission;
  }

  @override
  Future<LocationPermission> requestPermission() async {
    return requestedPermission;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    return position;
  }
}

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockGeolocatorPlatform mockGeolocator;
  late GeolocatorPlatform originalGeolocator;

  setUp(() async {
    fakeFirestore = FakeFirebaseFirestore();

    mockGeolocator = MockGeolocatorPlatform();
    originalGeolocator = GeolocatorPlatform.instance;

    await fakeFirestore.collection('hotels').add({
      'name': 'My Inn Hotel Kota Samarahan',
      'latitude': 1.46083,
      'longitude': 110.42002,
    });

    await fakeFirestore.collection('hotels').add({
      'name': 'Roxy Hotel Aiman',
      'latitude': 1.45467,
      'longitude': 110.44279,
    });

    await fakeFirestore.collection('hotels').add({
      'name': 'ABA Hotel Sarawak',
      'latitude': 1.440703,
      'longitude': 110.439342,
    });
  });

  tearDown(() {
    GeolocatorPlatform.instance = originalGeolocator;
  });

  testWidgets('Map page displays its title and location controls', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: fakeFirestore)),
    );

    await tester.pumpAndSettle();

    expect(find.text('StayEase Hotel Map'), findsOneWidget);
    expect(find.text('Hotel Locations'), findsOneWidget);
    expect(find.text('FCSIT'), findsOneWidget);
    expect(find.text('Locate Me'), findsOneWidget);
    expect(
      find.text('Tap Locate Me to find your nearest hotel.'),
      findsOneWidget,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Map page displays hotel markers from Firestore', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: fakeFirestore)),
    );

    await tester.pumpAndSettle();

    expect(find.text('My Inn Hotel Kota Samarahan'), findsOneWidget);
    expect(find.text('Roxy Hotel Aiman'), findsOneWidget);
    expect(find.text('ABA Hotel Sarawak'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Map page displays tooltips for map controls', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: fakeFirestore)),
    );

    await tester.pumpAndSettle();

    expect(find.byTooltip('Return to FCSIT'), findsOneWidget);
    expect(
      find.byTooltip('Find my location and nearest hotel'),
      findsOneWidget,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Tapping a hotel marker displays its name', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: fakeFirestore)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('My Inn Hotel Kota Samarahan'));
    await tester.pump();

    expect(
      find.text('My Inn Hotel Kota Samarahan'),
      findsNWidgets(2),
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('FCSIT button can be tapped', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: fakeFirestore)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('FCSIT'));
    await tester.pump();

    expect(find.text('FCSIT'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Locate Me displays a message when GPS is disabled', (
    WidgetTester tester,
  ) async {
    mockGeolocator.serviceEnabled = false;
    GeolocatorPlatform.instance = mockGeolocator;

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: fakeFirestore)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Locate Me'));
    await tester.pumpAndSettle();

    expect(
      find.text('Location services are disabled. Please enable GPS.'),
      findsOneWidget,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Locate Me displays a message when permission is denied', (
    WidgetTester tester,
  ) async {
    mockGeolocator.permission = LocationPermission.denied;
    mockGeolocator.requestedPermission = LocationPermission.denied;
    GeolocatorPlatform.instance = mockGeolocator;

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: fakeFirestore)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Locate Me'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Location permission denied. Please allow location access.',
      ),
      findsOneWidget,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Locate Me handles permanently denied permission', (
    WidgetTester tester,
  ) async {
    mockGeolocator.permission = LocationPermission.deniedForever;
    GeolocatorPlatform.instance = mockGeolocator;

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: fakeFirestore)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Locate Me'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Location permission permanently denied. '
        'Please enable it in your device settings.',
      ),
      findsOneWidget,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Locate Me finds the nearest hotel successfully', (
    WidgetTester tester,
  ) async {
    GeolocatorPlatform.instance = mockGeolocator;

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: fakeFirestore)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Locate Me'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Nearest hotel: My Inn Hotel Kota Samarahan'),
      findsOneWidget,
    );

    expect(find.byIcon(Icons.my_location), findsNWidgets(2));

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Locate Me handles an empty hotel collection', (
    WidgetTester tester,
  ) async {
    GeolocatorPlatform.instance = mockGeolocator;

    final emptyFirestore = FakeFirebaseFirestore();

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: emptyFirestore)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Locate Me'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Your location was found, but no hotels are available.',
      ),
      findsOneWidget,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
