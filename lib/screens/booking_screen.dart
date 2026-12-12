import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/hotel.dart';
import '../theme.dart';

String formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

class BookingScreen extends StatefulWidget {
  final Hotel hotel;
  const BookingScreen({super.key, required this.hotel});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTimeRange? _range;
  int _guests = 2;
  bool _saving = false;

  int get _nights => _range == null ? 0 : _range!.duration.inDays;
  num get _total => _nights * widget.hotel.price;

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _range,
      helpText: 'اختر تاريخ الوصول والمغادرة',
      saveText: 'تأكيد',
    );
    if (picked != null) setState(() => _range = picked);
  }

  Future<void> _book() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _range == null) return;
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('bookings')
          .add({
        'hotelId': widget.hotel.id,
        'hotelName': widget.hotel.name,
        'city': widget.hotel.city,
        'checkIn': Timestamp.fromDate(_range!.start),
        'checkOut': Timestamp.fromDate(_range!.end),
        'guests': _guests,
        'nights': _nights,
        'total': _total,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم الحجز بنجاح ✅')),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر إتمام الحجز، حاول مرة أخرى')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الحجز')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.hotel.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(widget.hotel.city),
          const SizedBox(height: 24),
          const Text('التواريخ',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickDates,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              _range == null
                  ? 'اختر تاريخ الوصول والمغادرة'
                  : '${formatDate(_range!.start)}  ←  ${formatDate(_range!.end)}',
            ),
          ),
          const SizedBox(height: 24),
          const Text('عدد الأفراد',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: _guests > 1 ? () => setState(() => _guests--) : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('$_guests',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              IconButton.filledTonal(
                onPressed: _guests < 10 ? () => setState(() => _guests++) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const Divider(height: 40),
          if (_range != null) ...[
            Text('عدد الليالي: $_nights'),
            const SizedBox(height: 6),
            Text(
              'الإجمالي: $_total ج.م',
              style: const TextStyle(
                fontSize: 20,
                color: kPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
          ],
          ElevatedButton(
            onPressed: (_range == null || _saving) ? null : _book,
            child: _saving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('تأكيد الحجز'),
          ),
        ],
      ),
    );
  }
}