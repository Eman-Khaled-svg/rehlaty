import 'package:flutter/material.dart';

import '../models/hotel.dart';
import '../theme.dart';
import 'booking_screen.dart';

class HotelDetailsScreen extends StatelessWidget {
  final Hotel hotel;
  const HotelDetailsScreen({super.key, required this.hotel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(hotel.name)),
      body: ListView(
        children: [
          Container(
            height: 200,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kPrimary, Color(0xFF3FB6BF)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            child: const Icon(Icons.hotel, size: 80, color: Colors.white70),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hotel.name,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.place, size: 18, color: kPrimary),
                    const SizedBox(width: 4),
                    Text(hotel.city),
                    const SizedBox(width: 16),
                    ...List.generate(
                      hotel.stars,
                      (_) => const Icon(Icons.star, size: 18, color: kAccent),
                    ),
                    const Spacer(),
                    Text('تقييم ${hotel.rating}'),
                  ],
                ),
                const Divider(height: 32),
                const Text(
                  'عن الفندق',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(hotel.description, style: const TextStyle(height: 1.6)),
                const SizedBox(height: 24),
                Text(
                  '${hotel.price} ج.م / الليلة',
                  style: const TextStyle(
                    fontSize: 20,
                    color: kPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BookingScreen(hotel: hotel),
                      ),
                    );
                  },
                  child: const Text('احجز الآن'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}