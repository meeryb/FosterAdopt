import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditAnnouncementPage extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> currentData;

  const EditAnnouncementPage({super.key, required this.docId, required this.currentData});

  @override
  State<EditAnnouncementPage> createState() => _EditAnnouncementPageState();
}

class _EditAnnouncementPageState extends State<EditAnnouncementPage> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.currentData['title']);
    _descController = TextEditingController(text: widget.currentData['description']);
  }

  Future<void> _updateAnnouncement() async {
    setState(() => _isUpdating = true);
    try {
      await FirebaseFirestore.instance.collection('announcements').doc(widget.docId).update({
        'title': _titleController.text,
        'description': _descController.text,
        'status_admin': 'en attente', // On remet en attente après modif
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Annonce mise à jour !")));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur : $e")));
    }
    setState(() => _isUpdating = false);
  }

  Future<void> _confirmDelete(BuildContext context) async {
  // Affiche la boîte de dialogue
  bool? confirm = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: const Text("Es-tu sûre de vouloir supprimer cette annonce ? Cette action est irréversible."),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // Annuler
            child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true), // Confirmer
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Supprimer", style: TextStyle(color: Colors.white)),
          ),
        ],
      );
    },
  );

  // Si l'utilisateur a cliqué sur "Supprimer"
  if (confirm == true) {
    _deleteAnnouncement();
  }
}

Future<void> _deleteAnnouncement() async {
  try {
    await FirebaseFirestore.instance.collection('announcements').doc(widget.docId).delete();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Annonce supprimée avec succès")),
      );
      Navigator.pop(context); // Retourne à la page "Mes Animaux"
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Erreur lors de la suppression : $e")),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier l'annonce"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _confirmDelete(context), // Appel de la popup
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: "Titre", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _descController, maxLines: 5, decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder())),
            const SizedBox(height: 30),
            _isUpdating 
              ? const CircularProgressIndicator() 
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent, minimumSize: const Size(double.infinity, 50)),
                  onPressed: _updateAnnouncement,
                  child: const Text("ENREGISTRER LES MODIFICATIONS", style: TextStyle(color: Colors.white)),
                ),
          ],
        ),
      ),
    );
  }
}