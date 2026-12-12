import 'package:cloud_firestore/cloud_firestore.dart';

class Hotel {
  final String id;
  final String name;
  final String city;
  final num price; // سعر الليلة بالجنيه
  final num rating;
  final int stars;
  final String description;

  Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.price,
    required this.rating,
    required this.stars,
    required this.description,
  });

  factory Hotel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Hotel(
      id: doc.id,
      name: d['name'] ?? '',
      city: d['city'] ?? '',
      price: d['price'] ?? 0,
      rating: d['rating'] ?? 0,
      stars: (d['stars'] ?? 0) as int,
      description: d['description'] ?? '',
    );
  }
}