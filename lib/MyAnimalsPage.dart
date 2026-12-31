import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:foster_adopt/EditAnnouncementPage.dart';
import 'package:foster_adopt/AnnouncesAdd.dart';
import 'package:foster_adopt/l10n/app_localizations.dart';

class MyAnimalsPage extends StatelessWidget {
  const MyAnimalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Mes Annonces"), centerTitle: true),
      body: StreamBuilder<QuerySnapshot>(
        // On récupère uniquement les annonces créées par l'utilisateur connecté
        stream: FirebaseFirestore.instance
            .collection('announcements')
            .where('userId', isEqualTo: user?.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Erreur de chargement"));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("Vous n'avez encore publié aucune annonce."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String status = data['status_admin'] ?? 'en attente';
              final String docId = docs[index].id;
              final List<dynamic> urls = data['imageUrls'] is List ? data['imageUrls'] : [];

              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EditAnnouncementPage(docId: docId, currentData: data)),
                ),
                child: Card(
                  clipBehavior: Clip.antiAlias, // Pour que l'image respecte l'arrondi de la carte
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- GRANDE IMAGE ---
                      Container(
                        height: 150, // Hauteur généreuse pour bien voir l'animal
                        width: double.infinity,
                        decoration: BoxDecoration(color: Colors.grey[200]),
                        child: urls.isNotEmpty
                            ? Image.network(urls[0], fit: BoxFit.cover)
                            : const Icon(Icons.pets, size: 50, color: Colors.grey),
                      ),

                      // --- INFOS ---
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['title'] ?? 'Sans titre',
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    "📍 ${data['city'] ?? 'Maroc'}",
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                            
                            // --- STATUT ET ÉDITION ---
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _buildStatusBadge(status),
                                const SizedBox(height: 8),
                                const Icon(Icons.edit_note, color: Colors.orangeAccent, size: 30),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "fab_my_animals",
        onPressed: () {
          final l10n = AppLocalizations.of(context)!;
          // On appelle exactement la même logique
          AnnouncesAdd.showCategorySelection(context, l10n);
        },
        backgroundColor: Colors.orangeAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
          );
        }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status.toLowerCase()) {
      case 'approuvée':
        color = Colors.green;
        label = "Approuvée";
        break;
      case 'rejetée':
        color = Colors.red;
        label = "Rejetée";
        break;
      default:
        color = Colors.orange;
        label = "En attente";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(12), border: Border.all(color: color)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}