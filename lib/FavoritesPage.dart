import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:foster_adopt/DetailsPage.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Favoris"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user?.uid)
            .collection('my_favorites')
            .orderBy('addedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Erreur de chargement"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text("Vous n'avez pas encore de favoris", 
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              
              // RÉCUPÉRATION SÉCURISÉE DE L'IMAGE
              final List<dynamic> urls = data['imageUrls'] is List ? data['imageUrls'] : [];
              final String firstImageUrl = urls.isNotEmpty ? urls[0] : "";

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: firstImageUrl.isNotEmpty && firstImageUrl.startsWith('http')
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(firstImageUrl, fit: BoxFit.cover),
                          )
                        : const Icon(Icons.pets, color: Colors.grey),
                  ),
                  title: Text(
                    data['title'] ?? 'Sans titre',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("📍 ${data['city'] ?? 'Maroc'}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () {
                      // Supprimer des favoris
                      docs[index].reference.delete();
                    },
                  ),
                  onTap: () {
                    // 1. On récupère l'ID du document (indispensable pour le bouton Partager bleu)
                    final String docId = snapshot.data!.docs[index].id; 
                    
                    // 2. On récupère les données de l'annonce
                    final Map<String, dynamic> data = snapshot.data!.docs[index].data() as Map<String, dynamic>;

                    // 3. On envoie les DEUX informations à la DetailsPage
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailsPage(
                          data: data, 
                          docId: docId, // On ajoute cette ligne
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}