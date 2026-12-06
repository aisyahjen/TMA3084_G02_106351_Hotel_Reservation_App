import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'room_type.dart';

class RoomListPage extends StatelessWidget {
  final String guestName;
  final String phone;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int guestCount;
  final RoomType roomType;
  final bool breakfastIncluded;

  const RoomListPage({
    super.key,
    required this.guestName,
    required this.phone,
    required this.checkInDate,
    required this.checkOutDate,
    required this.guestCount,
    required this.roomType,
    required this.breakfastIncluded,
  });

  final List<Map<String, dynamic>> rooms = const [
    {
      'name': 'Garden View Room',
      'description': 'A peaceful room overlooking our tropical garden.',
      'price': 180,
      'icon': Icons.park,
    },
    {
      'name': 'Ocean Breeze Room',
      'description': 'Enjoy a relaxing stay with a beautiful sea view.',
      'price': 250,
      'icon': Icons.waves,
    },
    {
      'name': 'Royal Suite',
      'description': 'A spacious suite with premium comfort and facilities.',
      'price': 420,
      'icon': Icons.king_bed,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F1EC),
      appBar: AppBar(
        title: const Text('Choose Your Room'),
        backgroundColor: const Color(0xFF183B35),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: const Color(0xFF183B35),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reservation Summary',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _summaryText('Guest', guestName),
                  _summaryText('Phone', phone),
                  _summaryText(
                    'Check-in',
                    '${checkInDate.day}/${checkInDate.month}/${checkInDate.year}',
                  ),
                  _summaryText(
                    'Checkout',
                    '${checkOutDate.day}/${checkOutDate.month}/${checkOutDate.year}',
                  ),
                  _summaryText('Guests', '$guestCount'),
                  _summaryText('Room preference', roomType.label),
                  _summaryText(
                    'Breakfast',
                    breakfastIncluded ? 'Included' : 'Not included',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Available Rooms',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...rooms.map((room) {
            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE8C98B),
                  child: Icon(
                    room['icon'] as IconData,
                    color: const Color(0xFF183B35),
                  ),
                ),
                title: Text(
                  room['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('RM ${room['price']} / night'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Text(room['description'] as String),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF183B35),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;

                        if (user == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please log in first.'),
                            ),
                          );
                          return;
                        }

                        try {
                          await FirebaseFirestore.instance
                              .collection('reservations')
                              .add({
                                'userId': user.uid,
                                'guestName': guestName,
                                'phone': phone,
                                'reservationDate': Timestamp.fromDate(
                                  checkInDate,
                                ),
                                'checkoutDate': Timestamp.fromDate(
                                  checkOutDate,
                                ),
                                'numberOfGuests': guestCount,
                                'roomPreference': roomType.label,
                                'breakfastIncluded': breakfastIncluded,
                                'roomName': room['name'],
                                'pricePerNight': room['price'],
                                'status': 'pending',
                                'createdAt': FieldValue.serverTimestamp(),
                              });

                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${room['name']} selected! Reservation saved.',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to save reservation: $e'),
                            ),
                          );
                        }
                      },
                      child: const Text('Select This Room'),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _summaryText(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        '$label: $value',
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}
