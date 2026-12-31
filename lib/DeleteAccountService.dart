import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:foster_adopt/MainScreen.dart';

class DeleteAccountService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Supprime l'intégralité des données de l'utilisateur et son compte Auth.
  Future<void> deleteUserAccount(BuildContext context) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      String uid = user.uid;

      // 1. Supprimer les annonces postées par l'utilisateur dans Firestore
      var announcements = await _db.collection('announcements').where('userId', isEqualTo: uid).get();
      for (var doc in announcements.docs) {
        await doc.reference.delete();
      }

      // 2. Supprimer les favoris ou autres données liées (optionnel selon ta structure)
      // var favorites = await _db.collection('favorites').where('userId', isEqualTo: uid).get();
      // for (var doc in favorites.docs) { await doc.reference.delete(); }

      // 3. Supprimer le document profil de l'utilisateur
      await _db.collection('users').doc(uid).delete();

      // 4. Supprimer l'utilisateur de Firebase Authentication
      await user.delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Votre compte et toutes vos données ont été supprimés."),
            backgroundColor: Colors.green,
          ),
        );

        // CORRECTION : Navigation explicite car tu n'utilises pas de routes nommées
        // On vide toute la pile de navigation pour revenir à l'écran racine
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const MainScreen()), // Assure-toi que MainScreen est importé
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _handleSensitiveActionError(context);
      } else {
        _showErrorSnackBar(context, "Erreur Firebase : ${e.message}");
      }
    } catch (e) {
      _showErrorSnackBar(context, "Une erreur inattendue est survenue : $e");
    }
  }

  void _handleSensitiveActionError(BuildContext context) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Action sensible : Veuillez vous déconnecter et vous reconnecter avant de supprimer votre compte."),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }
}