import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final reportController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text("Centre d'aide")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Comment pouvons-nous vous aider ?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Si vous avez un problème avec une annonce ou un utilisateur, décrivez-le ci-dessous."),
            const SizedBox(height: 20),
            TextField(
              controller: reportController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Décrivez votre problème ici...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
                onPressed: () async {
                  if (reportController.text.isNotEmpty) {
                    await FirebaseFirestore.instance.collection('reports').add({
                      'userId': FirebaseAuth.instance.currentUser?.uid,
                      'userEmail': FirebaseAuth.instance.currentUser?.email,
                      'message': reportController.text,
                      'timestamp': FieldValue.serverTimestamp(),
                    });
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Merci ! Votre message a été envoyé.")));
                    }
                  }
                },
                child: const Text("ENVOYER LA RÉCLAMATION", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}