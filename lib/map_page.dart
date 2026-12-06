import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, this.firestore});

  final FirebaseFirestore? firestore;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();

  FirebaseFirestore get _firestore =>
      widget.firestore ?? FirebaseFirestore.instance;

  // FCSIT Block A, UNIMAS
  static const LatLng _fcsitLocation = LatLng(1.46847, 110.42890);

  LatLng? _currentLocation;
  String _locationMessage = 'Tap Locate Me to find your nearest hotel.';
  bool _isLocating = false;

  Future<void> _locateMe() async {
    setState(() {
      _isLocating = true;
      _locationMessage = 'Getting your current location...';
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        setState(() {
          _locationMessage =
              'Location services are disabled. Please enable GPS.';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        setState(() {
          _locationMessage =
              'Location permission denied. Please allow location access.';
        });
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationMessage =
              'Location permission permanently denied. '
              'Please enable it in your device settings.';
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final current = LatLng(position.latitude, position.longitude);

      // Retrieve hotels from Firestore.
      final snapshot = await _firestore.collection('hotels').get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          _currentLocation = current;
          _locationMessage =
              'Your location was found, but no hotels are available.';
        });
        _mapController.move(current, 16);
        return;
      }

      String nearestHotel = '';
      double shortestDistance = double.infinity;

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final latitude = (data['latitude'] as num?)?.toDouble();
        final longitude = (data['longitude'] as num?)?.toDouble();
        final name = data['name'] as String?;

        if (latitude == null || longitude == null || name == null) {
          continue;
        }

        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          latitude,
          longitude,
        );

        if (distance < shortestDistance) {
          shortestDistance = distance;
          nearestHotel = name;
        }
      }

      if (!mounted) return;

      setState(() {
        _currentLocation = current;

        if (nearestHotel.isNotEmpty) {
          final distanceInKm = shortestDistance / 1000;

          _locationMessage =
              'Nearest hotel: $nearestHotel '
              '(${distanceInKm.toStringAsFixed(2)} km away)';
        } else {
          _locationMessage = 'No hotels with valid coordinates were found.';
        }
      });

      _mapController.move(current, 16);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _locationMessage = 'Unable to get location: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StayEase Hotel Map'),
        backgroundColor: const Color(0xFF183B35),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _firestore.collection('hotels').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Unable to load hotel locations.'),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final hotels = snapshot.data!.docs;

                final markers = <Marker>[];

                for (final hotel in hotels) {
                  final data = hotel.data();

                  final latitude = (data['latitude'] as num?)?.toDouble();

                  final longitude = (data['longitude'] as num?)?.toDouble();

                  final name = data['name'] as String?;

                  if (latitude == null || longitude == null || name == null) {
                    continue;
                  }

                  markers.add(
                    Marker(
                      point: LatLng(latitude, longitude),
                      width: 150,
                      height: 75,
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(name),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 36,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                              child: Text(
                                name,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                if (_currentLocation != null) {
                  markers.add(
                    Marker(
                      point: _currentLocation!,
                      width: 45,
                      height: 45,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 35,
                      ),
                    ),
                  );
                }

                return FlutterMap(
                  mapController: _mapController,
                  options: const MapOptions(
                    initialCenter: _fcsitLocation,
                    initialZoom: 15,
                    minZoom: 5,
                    maxZoom: 19,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.lesson_08_widgets',
                    ),
                    MarkerLayer(markers: markers),
                    ExpandableAttributionLayer(
                      expandedBuilder: (context) => const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('© OpenStreetMap contributors'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF183B35),
            child: Column(
              children: [
                const Text(
                  'Hotel Locations',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _locationMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Tooltip(
                      message: 'Return to FCSIT',
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _mapController.move(_fcsitLocation, 15);
                        },
                        icon: const Icon(Icons.school),
                        label: const Text('FCSIT'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Tooltip(
                      message: 'Find my location and nearest hotel',
                      child: ElevatedButton.icon(
                        onPressed: _isLocating ? null : _locateMe,
                        icon: const Icon(Icons.my_location),
                        label: Text(_isLocating ? 'Locating...' : 'Locate Me'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
