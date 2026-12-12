import 'package:cloud_firestore/cloud_firestore.dart';

class Place {
  final String id;
  final String name;
  final String city;
  final String category;
  final String description;
  final String story; // نص الحكاية اللي بتتقري صوتيًا

  Place({
    required this.id,
    required this.name,
    required this.city,
    required this.category,
    required this.description,
    required this.story,
  });

  factory Place.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Place(
      id: doc.id,
      name: d['name'] ?? '',
      city: d['city'] ?? '',
      category: d['category'] ?? '',
      description: d['description'] ?? '',
      story: d['story'] ?? '',
    );
  }
}