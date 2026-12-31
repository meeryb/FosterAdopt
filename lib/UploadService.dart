import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary_public/cloudinary_public.dart';

class UploadService {
  static bool isUploading = false; // État global

  static Future<bool> uploadAnnouncement({
    required List<File> images,
    required Map<String, dynamic> data,
    required String cloudinaryCloudName,
    required String cloudinaryPreset,
  }) async {
    if (isUploading) return false;
    isUploading = true;

    try {
      final cloudinary = CloudinaryPublic(cloudinaryCloudName, cloudinaryPreset, cache: false);
      List<String> imageUrls = [];

      for (var image in images) {
        CloudinaryResponse response = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(image.path, resourceType: CloudinaryResourceType.Image),
        );
        imageUrls.add(response.secureUrl);
      }

      data['imageUrls'] = imageUrls;
      data['createdAt'] = FieldValue.serverTimestamp();

      await FirebaseFirestore.instance.collection('announcements').add(data);
      
      isUploading = false;
      return true; // Succès
    } catch (e) {
      isUploading = false;
      return false; // Échec
    }
  }
}