import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:foster_adopt/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:foster_adopt/UploadService.dart';

class AnnouncesAdd {
  static final picker = ImagePicker();
  static List<File> _images = [];
  static bool _isUploading = false;

  // Variables de formulaire initialisées à null pour forcer le choix
  static String? _animalType;
  static String _selectedCategory = 'adoption';
  static String? _selectedCity;
  static String? _gender;
  static String? _lostFoundStatus;
  static bool _isVaccinated = false;
  static bool _isDeindexed = false;
  static bool _isNeutered = false;

  static final List<String> _marocCities = ['Casablanca', 'Rabat', 'Marrakech', 'Tanger', 'Agadir', 'Fès', 'Meknès', 'Oujda'];

  // ÉTAPE 1 : Sélection de la catégorie
  static void showCategorySelection(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.pets, color: Colors.blue), 
              title: Text(l10n.tabAdoption), 
              onTap: () { Navigator.pop(context); _selectedCategory = 'adoption'; _showForm(context, l10n); }
            ),
            ListTile(
              leading: const Icon(Icons.warning, color: Colors.red), 
              title: Text(l10n.tabUrgency), 
              onTap: () { Navigator.pop(context); _selectedCategory = 'urgency'; _showForm(context, l10n); }
            ),
            ListTile(
              leading: const Icon(Icons.search, color: Colors.orange), 
              title: Text(l10n.tabLost), 
              onTap: () { Navigator.pop(context); _selectedCategory = 'lost'; _showForm(context, l10n); }
            ),
          ],
        );
      },
    );
  }

  // ÉTAPE 2 : Le Formulaire
  static void _showForm(BuildContext context, AppLocalizations l10n) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final phoneController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20, right: 20, top: 10
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40, height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                ),

                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        "POSTER DANS : ${_selectedCategory.toUpperCase()}", 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                      ),
                    ),
                  ],
                ),
                const Divider(),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 15),
                        
                        // Sélection Image (OBLIGATOIRE)
                        GestureDetector(
                          onTap: () async {
                            final picked = await picker.pickMultiImage(imageQuality: 50);
                            if (picked.isNotEmpty) {
                              setModalState(() => _images = picked.take(3).map((f) => File(f.path)).toList());
                            }
                          },
                          child: Container(
                            height: 120, width: double.infinity,
                            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
                            child: _images.isEmpty 
                              ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  const Icon(Icons.add_a_photo), 
                                  RichText(text: const TextSpan(children: [
                                    TextSpan(text: "Ajouter des photos (max 3) ", style: TextStyle(color: Colors.black)),
                                    TextSpan(text: "*", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                  ]))
                                ])
                              : ListView(
                                  scrollDirection: Axis.horizontal, 
                                  children: _images.map((f) => Padding(
                                    padding: const EdgeInsets.all(4), 
                                    child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(f, fit: BoxFit.cover, width: 100))
                                  )).toList()
                                ),
                          ),
                        ),

                        // Animal Type (OBLIGATOIRE)
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          RichText(text: const TextSpan(children: [
                            TextSpan(text: "Animal: ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
                            TextSpan(text: "*", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          ])),
                          Radio<String>(value: 'Chat', groupValue: _animalType, onChanged: (v) => setModalState(() => _animalType = v)), const Text("Chat"),
                          Radio<String>(value: 'Chien', groupValue: _animalType, onChanged: (v) => setModalState(() => _animalType = v)), const Text("Chien"),
                        ]),

                        // Titre (OBLIGATOIRE)
                        TextField(
                          controller: titleController, 
                          decoration: InputDecoration(
                            label: RichText(text: const TextSpan(children: [
                              TextSpan(text: "Titre ", style: TextStyle(color: Colors.black54)),
                              TextSpan(text: "*", style: TextStyle(color: Colors.red)),
                            ])),
                          )
                        ),

                        TextField(controller: descController, decoration: const InputDecoration(labelText: "Description"), maxLines: 2),
                        
                        // Téléphone (OBLIGATOIRE - Mise à jour avec étoile rouge)
                        TextField(
                          controller: phoneController, 
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            label: RichText(text: const TextSpan(children: [
                              TextSpan(text: "Téléphone ", style: TextStyle(color: Colors.black54)),
                              TextSpan(text: "*", style: TextStyle(color: Colors.red)),
                            ])),
                          ),
                        ),
                        
                        const SizedBox(height: 10),

                        // Ville (OBLIGATOIRE)
                        Row(children: [
                          RichText(text: const TextSpan(children: [
                            TextSpan(text: "Ville ", style: TextStyle(color: Colors.black54)),
                            TextSpan(text: "*", style: TextStyle(color: Colors.red)),
                          ])),
                        ]),
                        DropdownButton<String>(
                          hint: const Text("Sélectionnez une ville"),
                          value: _selectedCity,
                          isExpanded: true,
                          items: _marocCities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (val) => setModalState(() => _selectedCity = val),
                        ),

                        if (_selectedCategory == 'adoption' ) ...[
                          const Divider(),
                          Row(children: [
                            RichText(text: const TextSpan(children: [
                              TextSpan(text: "Sexe: ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
                              TextSpan(text: "*", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            ])),
                            Radio<String>(value: 'M', groupValue: _gender, onChanged: (v) => setModalState(() => _gender = v)), const Text("Mâle"),
                            Radio<String>(value: 'F', groupValue: _gender, onChanged: (v) => setModalState(() => _gender = v)), const Text("Femelle"),
                          ]),
                          CheckboxListTile(title: const Text("Vacciné"), value: _isVaccinated, onChanged: (v) => setModalState(() => _isVaccinated = v!)),
                          CheckboxListTile(title: const Text("Vermifugé"), value: _isDeindexed, onChanged: (v) => setModalState(() => _isDeindexed = v!)),
                          CheckboxListTile(title: const Text("Castré / Neutre"), value: _isNeutered, onChanged: (v) => setModalState(() => _isNeutered = v!)),
                        ],

                        if (_selectedCategory == 'urgency') ...[
                          const Divider(),
                          Row(children: [
                            RichText(text: const TextSpan(children: [
                              TextSpan(text: "Sexe: ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
                              TextSpan(text: "*", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            ])),
                            Radio<String>(value: 'M', groupValue: _gender, onChanged: (v) => setModalState(() => _gender = v)), const Text("Mâle"),
                            Radio<String>(value: 'F', groupValue: _gender, onChanged: (v) => setModalState(() => _gender = v)), const Text("Femelle"),
                          ]),
                        ],

                        if (_selectedCategory == 'lost') ...[
                          const Divider(),
                          Row(children: [
                            RichText(text: const TextSpan(children: [
                              TextSpan(text: "Statut: ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
                              TextSpan(text: "*", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            ])),
                            Radio<String>(value: 'Lost', groupValue: _lostFoundStatus, onChanged: (v) => setModalState(() => _lostFoundStatus = v)), const Text("Perdu"),
                            Radio<String>(value: 'Found', groupValue: _lostFoundStatus, onChanged: (v) => setModalState(() => _lostFoundStatus = v)), const Text("Trouvé"),
                          ]),
                        ],

                        const SizedBox(height: 20),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orangeAccent, 
                            minimumSize: const Size(double.infinity, 55), 
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                          ),
                          onPressed: _isUploading ? null : () async {
                            bool isGenderNeeded = (_selectedCategory == 'adoption' || _selectedCategory == 'urgency');
                            bool isStatusNeeded = (_selectedCategory == 'lost');

                            // LOGIQUE DE VALIDATION MISE À JOUR : On ajoute la vérification du numéro
                            if (_images.isEmpty || 
                                titleController.text.trim().isEmpty || 
                                phoneController.text.trim().isEmpty || // Vérifie si le numéro est vide
                                _selectedCity == null || 
                                _animalType == null || 
                                (isGenderNeeded && _gender == null) || 
                                (isStatusNeeded && _lostFoundStatus == null)) {
                              
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text("Champs manquants"),
                                    content: const Text("Veuillez remplir tous les champs obligatoires (*) pour publier votre annonce."),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK", style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold))),
                                    ],
                                  );
                                },
                              );
                              return;
                            }

                            setModalState(() => _isUploading = true);
                            await _uploadAnnouncement(context, titleController.text, descController.text, phoneController.text);
                            setModalState(() => _isUploading = false);
                          },
                          child: _isUploading 
                            ? const CircularProgressIndicator(color: Colors.white) 
                            : const Text("PUBLIER L'ANNONCE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  // ÉTAPE 3 : Logique d'envoi vers Cloudinary & Firestore
  static Future<void> _uploadAnnouncement(BuildContext context, String title, String description, String phone) async {
    if (_images.isEmpty) return;

    Map<String, dynamic> announcementData = {
      'title': title,
      'description': description,
      'phone': phone,
      'animalType': _animalType,
      'category': _selectedCategory,
      'city': _selectedCity,
      'createdAt': FieldValue.serverTimestamp(),
      'userId': FirebaseAuth.instance.currentUser?.uid,
    };

    if (_selectedCategory == 'adoption' || _selectedCategory == 'urgency') {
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

    if (success) {
      _images = []; 
      // On réinitialise les variables pour le prochain ajout
      _animalType = null;
      _selectedCity = null;
      _gender = null;
      _lostFoundStatus = null;
      
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Annonce publiée avec succès !"), backgroundColor: Colors.green)
        );
      }
    }
  }
}