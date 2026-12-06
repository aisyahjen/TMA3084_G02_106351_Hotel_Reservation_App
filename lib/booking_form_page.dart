import 'package:flutter/material.dart';

import 'room_type.dart';
import 'validators.dart';
import 'room_list_page.dart';
import 'gemini_chat_page.dart';
import 'map_page.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  int _guestCount = 2;
  RoomType _selectedRoom = RoomType.standard;
  bool _breakfastIncluded = false;
  bool _acceptedPolicy = false;
  bool _dateError = false;
  bool _checkoutDateError = false;
  bool _policyError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selected != null) {
      setState(() {
        _checkInDate = selected;
        _dateError = false;

        if (_checkOutDate != null && !_checkOutDate!.isAfter(selected)) {
          _checkOutDate = null;
        }

        _checkoutDateError = false;
      });
    }
  }

  Future<void> _selectCheckOutDate() async {
    if (_checkInDate == null) return;

    final firstDate = _checkInDate!.add(const Duration(days: 1));
    final lastDate = firstDate.add(const Duration(days: 365));

    final selected = await showDatePicker(
      context: context,
      initialDate:
          _checkOutDate != null && _checkOutDate!.isAfter(_checkInDate!)
          ? _checkOutDate!
          : firstDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (selected != null) {
      setState(() {
        _checkOutDate = selected;
        _checkoutDateError = false;
      });
    }
  }

  void _reserveRoom() {
    final valid = _formKey.currentState!.validate();

    setState(() {
      _dateError = _checkInDate == null;
      _checkoutDateError =
          _checkOutDate == null ||
          (_checkInDate != null && !_checkOutDate!.isAfter(_checkInDate!));
      _policyError = !_acceptedPolicy;
    });

    if (!valid ||
        _checkInDate == null ||
        _checkoutDateError ||
        !_acceptedPolicy) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoomListPage(
          guestName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          checkInDate: _checkInDate!,
          checkOutDate: _checkOutDate!,
          guestCount: _guestCount,
          roomType: _selectedRoom,
          breakfastIncluded: _breakfastIncluded,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateText = _checkInDate == null
        ? 'Select your check-in date'
        : '${_checkInDate!.day}/${_checkInDate!.month}/${_checkInDate!.year}';

    final checkOutText = _checkOutDate == null
        ? 'Select your checkout date'
        : '${_checkOutDate!.day}/${_checkOutDate!.month}/${_checkOutDate!.year}';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F1EC),
      appBar: AppBar(
        title: const Text(
          'StayEase Reservations',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF183B35),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF183B35),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.hotel, color: Color(0xFFE8C98B), size: 34),
                      SizedBox(height: 12),
                      Text(
                        'Your next getaway\nstarts here.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Complete your details to reserve a room.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Guest Information',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Guest Name',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: BookingValidators.validateGuestName,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: BookingValidators.validatePhone,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Stay Details',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),

                // Check-in date
                InkWell(
                  onTap: _selectDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Check-in Date',
                      prefixIcon: const Icon(Icons.calendar_month),
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                      errorText: _dateError
                          ? 'Please select a check-in date'
                          : null,
                    ),
                    child: Text(dateText),
                  ),
                ),
                const SizedBox(height: 14),

                // Checkout date
                InkWell(
                  onTap: _selectCheckOutDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Checkout Date',
                      prefixIcon: const Icon(Icons.event_available),
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                      errorText: _checkoutDateError
                          ? 'Please select a valid checkout date'
                          : null,
                      helperText: _checkInDate == null
                          ? 'Select check-in date first'
                          : 'Must be after check-in date',
                    ),
                    child: Text(checkOutText),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Text(
                      'Number of Guests:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        '$_guestCount',
                        key: ValueKey<int>(_guestCount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF183B35),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _guestCount <= 2
                        ? const Color(0xFFF4F1EC)
                        : _guestCount <= 4
                        ? const Color(0xFFE8C98B).withValues(alpha: 0.25)
                        : const Color(0xFF183B35).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Slider(
                    value: _guestCount.toDouble(),
                    min: 1,
                    max: 6,
                    divisions: 5,
                    label: '$_guestCount guests',
                    activeColor: const Color(0xFF183B35),
                    onChanged: (value) {
                      setState(() => _guestCount = value.round());
                    },
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Choose Room Type',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                SegmentedButton<RoomType>(
                  segments: RoomType.values.map((room) {
                    return ButtonSegment<RoomType>(
                      value: room,
                      label: Text(room.label),
                      icon: const Icon(Icons.bed),
                    );
                  }).toList(),
                  selected: {_selectedRoom},
                  onSelectionChanged: (selection) {
                    setState(() => _selectedRoom = selection.first);
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include breakfast'),
                  subtitle: const Text('Add breakfast to your stay'),
                  secondary: const Icon(Icons.free_breakfast_outlined),
                  activeThumbColor: const Color(0xFF183B35),
                  value: _breakfastIncluded,
                  onChanged: (value) {
                    setState(() => _breakfastIncluded = value);
                  },
                ),
                const Divider(height: 24),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('I accept the hotel policy'),
                  value: _acceptedPolicy,
                  activeColor: const Color(0xFF183B35),
                  onChanged: (value) {
                    setState(() {
                      _acceptedPolicy = value ?? false;
                      if (_acceptedPolicy) {
                        _policyError = false;
                      }
                    });
                  },
                ),
                if (_policyError)
                  const Padding(
                    padding: EdgeInsets.only(left: 12),
                    child: Text(
                      'Please accept the hotel policy',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 20),

                // Reserve a Room button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _reserveRoom,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text(
                      'Reserve a Room',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF183B35),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Gemini AI button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GeminiChatPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text(
                      'Ask StayEase AI',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF183B35),
                      side: const BorderSide(color: Color(0xFF183B35)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Hotel Map button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MapPage()),
                      );
                    },
                    icon: const Icon(Icons.map_outlined),
                    label: const Text(
                      'View Hotel Map',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF183B35),
                      side: const BorderSide(color: Color(0xFF183B35)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
