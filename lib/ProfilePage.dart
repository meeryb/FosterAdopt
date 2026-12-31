import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:foster_adopt/DeleteAccountPage.dart';
import 'package:foster_adopt/EditProfilePage.dart';
import 'package:foster_adopt/HelpCenterPage.dart';
import 'package:foster_adopt/LoginPage.dart';
import 'package:foster_adopt/l10n/app_localizations.dart';
import 'package:foster_adopt/main.dart';


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  // --- LOGIQUE DE DÉCONNEXION ---
  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  void _confirmAccountDeletion(BuildContext context) {
  // Au lieu d'un showDialog, on navigue vers la nouvelle page de confirmation
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DeleteAccountPage()),
    );
  }

  void _showSignOutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Déconnexion"),
          content: const Text("Êtes-vous sûr de vouloir vous déconnecter ?"),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          actions: [
            // Bouton Annuler
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
            ),
            // Bouton Confirmer
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.pop(context); // Ferme le dialogue
                _signOut(context);      // Exécute la déconnexion
              },
              child: const Text("Se déconnecter", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }


  // --- LOGIQUE DE CHANGEMENT DE LANGUE ---
  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Choisir la langue / Select Language",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: const Text("🇫🇷", style: TextStyle(fontSize: 24)),
                title: const Text("Français"),
                onTap: () {
                  localeNotifier.value = const Locale('fr');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Text("🇬🇧", style: TextStyle(fontSize: 24)),
                title: const Text("English"),
                onTap: () {
                  localeNotifier.value = const Locale('en');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Text("🇲🇦", style: TextStyle(fontSize: 24)),
                title: const Text("العربية"),
                onTap: () {
                  localeNotifier.value = const Locale('ar');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header avec dégradé et photo
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 150,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orangeAccent, Colors.deepOrange],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                  ),
                ),
                Positioned(
                  top: 100,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 47,
                      backgroundColor: Colors.grey[200],
                      child: const Icon(Icons.person, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),

            // Infos Utilisateur
            Text(
              user?.displayName ?? "Utilisateur Foster & Adopt",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              user?.email ?? "email@exemple.com",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // --- MENU DES OPTIONS ---
            
            _buildProfileItem(
              icon: Icons.edit,
              title: "Modifier mon profil",
              onTap: () async {
                // 1. On attend que l'utilisateur revienne de la page de modification
                final result = await Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const EditProfilePage())
                );

                // 2. Si result est true (ce qu'on a configuré dans le pop), on rafraîchit
                if (result == true) {
                  setState(() {
                    // Ce setState vide force la reconstruction de ProfilePage
                    // Il va relire le displayName mis à jour de ton chat Kitkata ou Bimo !
                  });
                }
              },
            ),

            // NOUVEAU : SÉLECTEUR DE LANGUE
            _buildProfileItem(
              icon: Icons.language,
              title: "Langue / Language / اللغة",
              subtitle: Localizations.localeOf(context).languageCode.toUpperCase(),
              onTap: () => _showLanguagePicker(context),
            ),

            _buildProfileItem(
              icon: Icons.delete_forever,
              title: "Supprimer mon compte",
              subtitle: "Action irréversible",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DeleteAccountPage()),
                );
              },
            ),
            
            _buildProfileItem(
              icon: Icons.help_outline,
              title: "Centre d'aide",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpCenterPage())),
            ),
            
            const Divider(height: 40, indent: 20, endIndent: 20),

            // Bouton Déconnexion
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListTile(
                onTap: () => _showSignOutConfirmation(context), // Appel du dialogue de confirmation
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text("Se déconnecter", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                tileColor: Colors.red.withOpacity(0.05),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Widget réutilisable pour les lignes du menu amélioré
  Widget _buildProfileItem({
    required IconData icon, 
    required String title, 
    String? subtitle,
    required VoidCallback onTap,
    Color textColor = Colors.black, // Ajout du paramètre de couleur (noir par défaut)
  }) {
    // Si la couleur est rouge, on adapte aussi l'icône et le style
    final bool isCritical = textColor == Colors.red;

    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (isCritical ? Colors.red : Colors.orange).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: isCritical ? Colors.red : Colors.orange),
      ),
      title: Text(
        title, 
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: textColor, // Applique la couleur au titre
        )
      ),
      // Le subtitle est de retour !
      subtitle: subtitle != null 
          ? Text(subtitle, style: const TextStyle(fontSize: 12)) 
          : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
    );
  }
}