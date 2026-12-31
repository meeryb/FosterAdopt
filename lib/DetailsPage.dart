import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import indispensable

class DetailsPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  const DetailsPage({super.key, required this.data, required this.docId});

  // --- LOGIQUE D'APPEL TÉLÉPHONIQUE ---
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  void _showZoomedImage(BuildContext context, List<dynamic> allUrls, int initialIndex) {
    showDialog(
      context: context,
      builder: (context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: PhotoViewGallery.builder(
          scrollPhysics: const BouncingScrollPhysics(),
          itemCount: allUrls.length,
          builder: (context, index) {
            return PhotoViewGalleryPageOptions(
              imageProvider: NetworkImage(allUrls[index]),
              initialScale: PhotoViewComputedScale.contained,
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2.0,
            );
          },
          pageController: PageController(initialPage: initialIndex),
          backgroundDecoration: const BoxDecoration(color: Colors.black),
        ),
      ),
    );
  }

  void _shareAnnouncement(BuildContext context) {
    final String title = data['title'] ?? 'Animal';
    final String city = data['city'] ?? 'Maroc';
    final String description = data['description'] ?? '';
    final String appLink = "https://fosteradopt.ma/annonces/$docId";

    final String fullMessage = 
        "🐾 *Aidez-moi à trouver une famille !*\n\n"
        "📍 Ville : $city\n"
        "🐶 Sujet : $title\n\n"
        "$description\n\n"
        "Consultez l'annonce ici : $appLink";

    Share.share(fullMessage, subject: "Regardez cette annonce sur Foster & Adopt");
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> urls = data['imageUrls'] ?? [];
    String category = data['category'] ?? 'adoption';
    final PageController _controller = PageController();
    final String userId = data['userId'] ?? ''; // On récupère l'ID du posteur

    return Scaffold(
      appBar: AppBar(
        title: Text(data['category']?.toUpperCase() ?? 'DÉTAILS'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. SLIDER D'IMAGES ---
            if (urls.isNotEmpty)
              Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  SizedBox(
                    height: 350,
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: urls.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => _showZoomedImage(context, urls, index), 
                          child: Image.network(
                            urls[index],
                            width: MediaQuery.of(context).size.width,
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),
                  ),
                  if (urls.length > 1)
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          urls.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              )
            else
              Container(
                height: 250,
                color: Colors.grey[200],
                child: const Center(child: Icon(Icons.image_not_supported, size: 50)),
              ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- 2. TITRE ET STATUT ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "${data['title']} (${data['animalType'] ?? 'Animal'})",
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (category == 'lost')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: data['status'] == 'Lost' ? Colors.red : Colors.green,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            data['status'] == 'Lost' ? "PERDU" : "TROUVÉ",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text("📍 ${data['city']}", style: const TextStyle(fontSize: 16, color: Colors.grey)),
                  
                  const Divider(height: 30),

                  // --- 3. DESCRIPTION ---
                  const Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    data['description'] ?? 'Aucune description fournie.',
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),

                  const SizedBox(height: 20),

                  // --- 4. INFOS SANTÉ ---
                  if (category == 'adoption') ...[
                    const Text("Informations", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _buildInfoRow(Icons.transgender, "Sexe", data['gender'] == 'M' ? 'Mâle' : 'Femelle'),
                    _buildInfoRow(Icons.medical_services_outlined, "Vacciné", data['isVaccinated'] == true ? 'Oui' : 'Non'),
                    _buildInfoRow(Icons.bug_report_outlined, "Vermifugé", data['isDeindexed'] == true ? 'Oui' : 'Non'),
                    _buildInfoRow(Icons.content_cut_outlined, "Castré / Neutre", data['isNeutered'] == true ? 'Oui' : 'Non'),
                  ],

                  const Divider(height: 40),

                  // --- 5. NOUVELLE PLACE DU PROFIL (TOUT EN BAS) ---
                  const Text("Contact de l'annonceur", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  
                  userId.isEmpty 
                    ? _buildProfileRow("Utilisateur anonyme", data['phone'] ?? '')
                    : FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
                        builder: (context, snapshot) {
                          String nameToShow = "Utilisateur anonyme";
                          
                          if (snapshot.hasData && snapshot.data!.exists) {
                            final userData = snapshot.data!.data() as Map<String, dynamic>?;
                            
                            if (userData != null) {
                              // SOLUTION DIRECTE : On utilise la clé exacte de ta base de données
                              nameToShow = userData['displayName'] ?? "Utilisateur sans nom";
                            }
                          }

                          return _buildProfileRow(nameToShow, data['phone'] ?? '');
                        },
                      )
                  ,
                  const SizedBox(height: 25),

                  // --- 6. BOUTON PARTAGER ---
                  ElevatedButton.icon(
                    onPressed: () => _shareAnnouncement(context),
                    icon: const Icon(Icons.share, color: Colors.white),
                    label: const Text(
                      "PARTAGER L'ANNONCE",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 2,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // --- 7. BOUTON WHATSAPP ---
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final phone = data['phone'] ?? '';
                        final title = data['title'] ?? 'votre annonce';
                        final cleanPhone = phone.replaceAll(RegExp(r'\D'), ''); 
                        final message = "Bonjour, je vous contacte depuis Foster & Adopt pour votre annonce : $title";
                        final whatsappUrl = Uri.parse("https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}");

                        if (await canLaunchUrl(whatsappUrl)) {
                          await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Impossible d'ouvrir WhatsApp")),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.message, color: Colors.white),
                      label: const Text("Contacter sur WhatsApp"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- COMPOSANT VISUEL DE LA LIGNE DE PROFIL ---
  Widget _buildProfileRow(String name, String phone) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 25,
            backgroundColor: Colors.orangeAccent,
            child: Icon(Icons.person, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          // Icône d'appel intégrée dans un cercle blanc épuré
          CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              onPressed: () => _makePhoneCall(phone),
              icon: const Icon(Icons.phone, color: Colors.blueAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.orangeAccent),
          const SizedBox(width: 10),
          Text("$label : ", style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }
}