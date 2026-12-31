import 'package:flutter/material.dart';
import 'package:foster_adopt/AuthService.dart';
import 'package:foster_adopt/MainScreen.dart';
import 'package:foster_adopt/RegisterPage.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final AuthService _auth = AuthService();
  bool isLoading = false;

  Future<void> _resetPassword() async {
    if (emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez entrer votre email d'abord")),
      );
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(emailController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lien de réinitialisation envoyé à ${emailController.text.trim()}")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur : vérifiez l'email ou votre connexion")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 30.0),
        child: Column(
          children: [
            const Icon(Icons.pets, size: 100, color: Colors.orangeAccent),
            const Text("Connexion", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Mot de passe", border: OutlineInputBorder()),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _resetPassword,
                child: const Text(
                  "Mot de passe oublié ?",
                  style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 20),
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
                  setState(() => isLoading = true);
                  print("DEBUG: Tentative de connexion pour ${emailController.text.trim()}");

                  final user = await _auth.loginWithEmail(
                    emailController.text.trim(), 
                    passController.text
                  );

                  if (user != null) {
                    print("DEBUG: Connexion réussie : ${user.uid}");
                    if (mounted) {
                      print("DEBUG: Navigation vers home...");
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => const MainScreen())
                      );
                    }
                  } else {
                    print("DEBUG: Échec de connexion (user est NULL)");
                    setState(() => isLoading = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Email ou mot de passe incorrect")),
                    );
                  }
                },
                child: const Text("SE CONNECTER", style: TextStyle(color: Colors.white)),
              ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterPage()));
              },
              child: const Text("Créer un compte", style: TextStyle(color: Colors.orange)),
            ),

            const SizedBox(height: 10),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Navigator.pop(context); 
              },
              child: const Text(
                "Continuer en tant que visiteur",
                style: TextStyle(
                  color: Colors.grey,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),

      ),
    );
  }
}