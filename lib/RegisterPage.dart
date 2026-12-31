import 'package:flutter/material.dart';
import 'package:foster_adopt/AuthService.dart';
import 'package:foster_adopt/MainScreen.dart'; // Importe MainScreen au lieu de AnnouncesPage
import 'package:firebase_auth/firebase_auth.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final _nameController = TextEditingController(); // Ton contrôleur de nom est déjà là
  final AuthService _auth = AuthService();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inscription")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            const Icon(Icons.app_registration, size: 80, color: Colors.orangeAccent),
            const SizedBox(height: 20),
            // CHAMP NOM D'UTILISATEUR
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nom d'utilisateur",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Mot de passe (min 6)", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),
            if (isLoading)
              const CircularProgressIndicator()
            else
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () async {
                  if (_nameController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Veuillez entrer un nom d'utilisateur")),
                    );
                    return;
                  }

                  setState(() => isLoading = true);
                  
                  // 1. Création du compte
                  final userResult = await _auth.registerWithEmail(
                    emailController.text.trim(), 
                    passController.text,
                    _nameController.text.trim(),
                  );

                  if (userResult != null) {
                    // --- BLOC VÉRIFICATION EMAIL ---
                    User? user = FirebaseAuth.instance.currentUser;
                    if (user != null && !user.emailVerified) {
                      await user.sendEmailVerification();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Compte créé ! Vérifiez votre email avant de vous connecter."),
                            duration: Duration(seconds: 5),
                          ),
                        );
                      }
                    }
                    // --------------------------------

                    if (mounted) {
                      // 2. Navigation vers MainScreen
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => const MainScreen()),
                        (route) => false,
                      );
                    }
                  } else {
                    setState(() => isLoading = false);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Erreur d'inscription")),
                      );
                    }
                  }
                },
                child: const Text("S'INSCRIRE", style: TextStyle(color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }
}