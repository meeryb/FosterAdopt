import 'package:cloud_firestore/cloud_firestore.dart';

class Announcement {
  final String? id;
  final String title;
  final String description;
  final String category;
  final List<String> imageUrls; // On utilise une liste car tu en as plusieurs
  final String city;
  final String phone;
  final String? animalType;
  final String? gender;
  final bool isVaccinated;
  final bool isDeindexed;
  final bool isNeutered;
  final String userId;
  final DateTime createdAt;

  Announcement({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.imageUrls,
    required this.city,
    required this.phone,
    this.animalType,
    this.gender,
    this.isVaccinated = false,
    this.isDeindexed = false,
    this.isNeutered = false,
    required this.userId,
    required this.createdAt,
  });

  // Pour transformer le JSON de Firebase en objet Announcement
  factory Announcement.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return Announcement(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      city: data['city'] ?? '',
      phone: data['phone'] ?? '',
      animalType: data['animalType'],
      gender: data['gender'],
      isVaccinated: data['isVaccinated'] ?? false,
      isDeindexed: data['isDeindexed'] ?? false,
      isNeutered: data['isNeutered'] ?? false,
      userId: data['userId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}