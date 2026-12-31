import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:foster_adopt/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:foster_adopt/DetailsPage.dart';
import 'package:foster_adopt/FilterSheet.dart';
import 'package:foster_adopt/UploadService.dart';
import 'package:foster_adopt/LoginPage.dart';
import 'package:foster_adopt/AnnouncesAdd.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AnnouncesPage extends StatefulWidget {
  const AnnouncesPage({super.key});

  @override
  State<AnnouncesPage> createState() => _AnnouncesPageState();
}

class _AnnouncesPageState extends State<AnnouncesPage> {
  List<File> _images = []; 
  final picker = ImagePicker();
  bool _isUploading = false;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  
  Map<String, dynamic> _activeFilters = {
    'city': 'Toutes',
    'animalType': 'Tous',
    'isVaccinated': false,
    'isDeindexed': false,
    'isNeutered': false,
    'sortBy': 'newest',
  };

  String _selectedCategory = 'adoption';
  String _selectedCity = 'Casablanca';
  String _animalType = 'Chat'; 
  String _gender = 'M';
  String _lostFoundStatus = 'Lost'; 
  bool _isVaccinated = false;
  bool _isDeindexed = false;
  bool _isNeutered = false;

  late Stream<QuerySnapshot> _adoptionStream;
late Stream<QuerySnapshot> _urgencyStream;
late Stream<QuerySnapshot> _lostStream;

@override
void initState() {
  super.initState();
  // On initialise les streams une seule fois
  _adoptionStream = FirebaseFirestore.instance
      .collection('announcements')
      .where('category', isEqualTo: 'adoption')
      .orderBy('createdAt', descending: true)
      .snapshots();

  _urgencyStream = FirebaseFirestore.instance
      .collection('announcements')
      .where('category', isEqualTo: 'urgency')
      .orderBy('createdAt', descending: true)
      .snapshots();

  _lostStream = FirebaseFirestore.instance
      .collection('announcements')
      .where('category', isEqualTo: 'lost')
      .orderBy('createdAt', descending: true)
      .snapshots();
}

  String _getOptimizedUrl(String originalUrl) {
  // On insère les paramètres d'optimisation : 
  // w_400 (largeur), c_fill (recadrage), q_auto (qualité auto), f_auto (format auto)
  if (originalUrl.contains("cloudinary.com")) {
    return originalUrl.replaceAll("/upload/", "/upload/w_400,c_fill,q_auto,f_auto/");
  }
  return originalUrl;
}

  Future<void> _toggleFavorite(Map<String, dynamic> data, String docId) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return; // Sécurité (normalement gérée par le bouton +)

  // Chemin vers la collection personnelle de l'utilisateur
  final favRef = FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('my_favorites')
      .doc(docId); // On utilise le même ID que l'annonce pour éviter les doublons

  final doc = await favRef.get();

  if (doc.exists) {
    // Si l'annonce est déjà en favori, on la retire
    await favRef.delete();
  } else {
    // Sinon, on l'ajoute avec les infos nécessaires pour l'afficher sur la page favoris
    await favRef.set({
      'title': data['title'],
      'city': data['city'],
      'imageUrls': data['imageUrls'],
      'category': data['category'],
      'phone': data['phone'],
      'addedAt': FieldValue.serverTimestamp(),
    });
  }
}

  final List<String> _marocCities = ['Casablanca', 'Rabat', 'Marrakech', 'Tanger', 'Agadir', 'Fès', 'Meknès', 'Oujda'];

  // --- LOGIQUE MODE VISITEUR ---
  void _handleFloatingActionButton(BuildContext context, AppLocalizations l10n) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Si pas de compte : on affiche l'alerte
      _showLoginRequiredDialog(context);
    } else {
      // Si connecté : on ouvre la sélection de catégorie
      _showCategorySelection(context, l10n);
    }
  }

  void _showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Connexion requise"),
        content: const Text("Vous devez être connecté pour publier une annonce sur Foster & Adopt."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
            onPressed: () {
              Navigator.pop(context); // Fermer le dialogue
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
            child: const Text("Se connecter", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  // -----------------------------

  Future<void> _uploadAnnouncement(String title, String description, String phone) async {
    if (_images.isEmpty || UploadService.isUploading) return;

    setState(() { _isUploading = true; });

    Map<String, dynamic> announcementData = {
      'title': title,
      'description': description,
      'phone': phone,
      'animalType': _animalType,
      'category': _selectedCategory,
      'city': _selectedCity,
      'createdAt': FieldValue.serverTimestamp(),
      'userId': FirebaseAuth.instance.currentUser?.uid, // On lie l'annonce à l'ID de l'utilisateur
    };

    if (_selectedCategory == 'adoption') {
      announcementData.addAll({
        'gender': _gender,
        'isVaccinated': _isVaccinated,
        'isDeindexed': _isDeindexed,
        'isNeutered': _isNeutered,
      });
    } else if (_selectedCategory == 'lost') {
      announcementData['status'] = _lostFoundStatus;
    }

    bool success = await UploadService.uploadAnnouncement(
      images: _images,
      data: announcementData,
      cloudinaryCloudName: 'duyp8pvt4',
      cloudinaryPreset: 'foster_preset',
    );

    if (mounted) {
      setState(() {
        _isUploading = false;
        if (success) _images = [];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? "Annonce publiée avec succès !" : "Erreur lors de la publication"),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Widget _buildAnnouncementsStream(String category) {
  return StreamBuilder<QuerySnapshot>(
    // On garde le stream stable pour éviter les reconnexions inutiles
    stream: FirebaseFirestore.instance
        .collection('announcements')
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) return const Center(child: Text("Erreur de connexion"));
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }

      final allDocs = snapshot.data!.docs;
      
      final filteredDocs = allDocs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final title = (data['title'] ?? '').toString().toLowerCase();
        
        bool matchesSearch = title.contains(_searchQuery);
        bool matchesCity = _activeFilters['city'] == 'Toutes' || (data['city'] ?? '') == _activeFilters['city'];
        bool matchesAnimal = _activeFilters['animalType'] == 'Tous' || (data['animalType'] ?? '') == _activeFilters['animalType'];
        bool matchesVaccin = _activeFilters['isVaccinated'] == false || (data['isVaccinated'] ?? false) == true;
        bool matchesVermifuge = _activeFilters['isDeindexed'] == false || (data['isDeindexed'] ?? false) == true;
        bool matchesNeutered = _activeFilters['isNeutered'] == false || (data['isNeutered'] ?? false) == true;
        
        return matchesSearch && matchesCity && matchesAnimal && matchesVaccin && matchesVermifuge && matchesNeutered;
      }).toList();

      if (filteredDocs.isEmpty) return const Center(child: Text("Aucun résultat"));

      return RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 500));
          if (mounted) setState(() {}); 
        },
        child: ListView.builder(
          // SOLUTION AU CLIGNOTEMENT : La clé préserve l'état de l'onglet
          key: PageStorageKey<String>(category), 
          padding: const EdgeInsets.all(10),
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final doc = filteredDocs[index]; 
            final data = doc.data() as Map<String, dynamic>; 
            final String docId = doc.id; 
            final List<dynamic> urls = data['imageUrls'] is List ? data['imageUrls'] : []; 

            return GestureDetector(
              onTap: () => Navigator.push(
                context, 
                MaterialPageRoute(
                  builder: (context) => DetailsPage(data: data, docId: docId),
                ),
              ),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 3,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (urls.isNotEmpty)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                            child: CachedNetworkImage(
                              imageUrl: _getOptimizedUrl(urls[0]), 
                              height: 150, 
                              width: double.infinity, 
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                height: 150,
                                color: Colors.grey[200],
                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              ),
                              errorWidget: (context, url, error) => const Icon(Icons.error),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: StreamBuilder<DocumentSnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(FirebaseAuth.instance.currentUser?.uid)
                                  .collection('my_favorites')
                                  .doc(docId)
                                  .snapshots(),
                              builder: (context, favSnapshot) {
                                bool isFav = favSnapshot.hasData && favSnapshot.data!.exists;

                                return CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.white.withOpacity(0.8),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    iconSize: 20,
                                    icon: Icon(
                                      isFav ? Icons.favorite : Icons.favorite_border,
                                      color: isFav ? Colors.red : Colors.grey,
                                    ),
                                    onPressed: () => _toggleFavorite(data, docId),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (category == 'lost')
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                data['status'] == 'Lost' ? "🔴 PERDU" : "🟢 TROUVÉ", 
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)
                              ),
                            ),
                          Text(
                            data['title'] ?? 'Sans titre', 
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "📍 ${data['city'] ?? 'Maroc'}", 
                            style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.w500)
                          ),
                          if (category == 'adoption' || category == 'urgency') ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 5, 
                              runSpacing: 5,
                              children: [
                                if (data['gender'] != null)
                                  _buildSmallBadge(
                                    data['gender'] == 'M' ? "♂️ Mâle" : "♀️ Femelle", 
                                    color: data['gender'] == 'M' ? Colors.blue : Colors.pink
                                  ),
                                if (data['isVaccinated'] == true) _buildSmallBadge("💉 Vacciné"),
                                if (data['isDeindexed'] == true) _buildSmallBadge("💊 Vermifugé"),
                                if (data['isNeutered'] == true) _buildSmallBadge("✂️ Castré/Neutre"),
                              ]
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

  Widget _buildSmallBadge(String label, {Color color = Colors.orange}) {
    Color textColor = color == Colors.blue ? Colors.blue[900]! : (color == Colors.pink ? Colors.pink[900]! : Colors.orange[900]!);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textColor)),
    );
  }

@override
Widget build(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;

  return DefaultTabController(
    length: 3,
    child: Scaffold(
      appBar: AppBar(
        // On force le titre et la barre de recherche à rester à gauche
        title: Directionality(
          textDirection: TextDirection.ltr,
          child: _isSearching
              ? Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: l10n.searchHint, // Utilisation de la traduction
                      border: InputBorder.none,
                      hintStyle: const TextStyle(color: Colors.black38),
                      prefixIcon: const Icon(Icons.search, color: Colors.black38),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                  ),
                )
              : Text(l10n.appTitle),
        ),
        centerTitle: false, // Empêche le titre de sauter au centre en Arabe
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _searchQuery = "";
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () async {
              final result = await showModalBottomSheet<Map<String, dynamic>>(
                context: context,
                builder: (context) => FilterSheet(
                  category: _selectedCategory,
                  currentFilters: _activeFilters,
                ),
              );
              if (result != null) setState(() => _activeFilters = result);
            },
          ),
        ],
        // On force les onglets à garder l'ordre Adoption -> Urgence -> Perdu
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: TabBar(
              
              tabs: [
                Tab(text: l10n.tabAdoption),
                Tab(text: l10n.tabUrgency),
                Tab(text: l10n.tabLost),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        children: [
          _buildAnnouncementsStream('adoption'),
          _buildAnnouncementsStream('urgency'),
          _buildAnnouncementsStream('lost'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "fab_announces",
        onPressed: () {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) {
            _showLoginRequiredDialog(context);
          } else {
            // APPEL À LA CLASSE EXTERNE
            AnnouncesAdd.showCategorySelection(context, l10n);
          }
        },
        backgroundColor: Colors.orangeAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    ),
  );
}

  void _showCategorySelection(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.pets, color: Colors.blue), title: Text(l10n.tabAdoption), onTap: () { Navigator.pop(context); setState(() => _selectedCategory = 'adoption'); _showForm(context, l10n); }),
            ListTile(leading: const Icon(Icons.warning, color: Colors.red), title: Text(l10n.tabUrgency), onTap: () { Navigator.pop(context); setState(() => _selectedCategory = 'urgency'); _showForm(context, l10n); }),
            ListTile(leading: const Icon(Icons.search, color: Colors.orange), title: Text(l10n.tabLost), onTap: () { Navigator.pop(context); setState(() => _selectedCategory = 'lost'); _showForm(context, l10n); }),
          ],
        );
      },
    );
  }

  void _showForm(BuildContext context, AppLocalizations l10n) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final phoneController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [  
                  Text("POSTER DANS : ${_selectedCategory.toUpperCase()}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: () async {
                      final picked = await picker.pickMultiImage(imageQuality: 50);
                      if (picked.isNotEmpty) {
                        setModalState(() => _images = picked.take(3).map((f) => File(f.path)).toList());
                      }
                    },
                    child: Container(
                      height: 100, width: double.infinity,
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
                      child: _images.isEmpty 
                        ? const Icon(Icons.add_a_photo) 
                        : ListView(scrollDirection: Axis.horizontal, children: _images.map((f) => Padding(padding: const EdgeInsets.all(4), child: Image.file(f))).toList()),
                    ),
                  ),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text("Animal: "),
                    Radio(value: 'Chat', groupValue: _animalType, onChanged: (v) => setModalState(() => _animalType = v.toString())), const Text("Chat"),
                    Radio(value: 'Chien', groupValue: _animalType, onChanged: (v) => setModalState(() => _animalType = v.toString())), const Text("Chien"),
                  ]),
                  TextField(controller: titleController, decoration: const InputDecoration(labelText: "Titre")),
                  TextField(controller: descController, decoration: const InputDecoration(labelText: "Description")),
                  TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Téléphone"), keyboardType: TextInputType.phone),
                  DropdownButton<String>(
                    value: _selectedCity,
                    isExpanded: true,
                    items: _marocCities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) => setModalState(() => _selectedCity = val!),
                  ),
                  if (_selectedCategory == 'adoption') ...[
                    Row(children: [
                      const Text("Sexe: "),
                      Radio(value: 'M', groupValue: _gender, onChanged: (v) => setModalState(() => _gender = v.toString())), const Text("Mâle"),
                      Radio(value: 'F', groupValue: _gender, onChanged: (v) => setModalState(() => _gender = v.toString())), const Text("Femelle"),
                    ]),
                    CheckboxListTile(title: const Text("Vacciné"), value: _isVaccinated, onChanged: (v) => setModalState(() => _isVaccinated = v!)),
                    CheckboxListTile(title: const Text("Vermifugé"), value: _isDeindexed, onChanged: (v) => setModalState(() => _isDeindexed = v!)),
                    CheckboxListTile(title: const Text("Castré / Neutre"), value: _isNeutered, onChanged: (v) => setModalState(() => _isNeutered = v!)),
                  ],
                  if (_selectedCategory == 'lost') ...[
                    Row(children: [
                      const Text("Statut: "),
                      Radio(value: 'Lost', groupValue: _lostFoundStatus, onChanged: (v) => setModalState(() => _lostFoundStatus = v.toString())), const Text("Perdu"),
                      Radio(value: 'Found', groupValue: _lostFoundStatus, onChanged: (v) => setModalState(() => _lostFoundStatus = v.toString())), const Text("Trouvé"),
                    ]),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent, minimumSize: const Size(double.infinity, 50)),
                    onPressed: _isUploading ? null : () async {
                      await _uploadAnnouncement(titleController.text, descController.text, phoneController.text);
                      if (mounted) Navigator.pop(context);
                    },
                    child: _isUploading ? const CircularProgressIndicator(color: Colors.white) : const Text("Publier", style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        });
      },
    );
  }
}