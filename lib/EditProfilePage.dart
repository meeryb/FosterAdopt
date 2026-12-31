import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:foster_adopt/AuthService.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _user = FirebaseAuth.instance.currentUser;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(); 
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();
  
  String _currentPhone = ""; 
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // CORRECTION : On s'assure de récupérer le nom réel de Firebase Auth
    _nameController.text = _user?.displayName ?? "";
    _emailController.text = _user?.email ?? "";
    _fetchUserPhone(); 
  }

  Future<void> _fetchUserPhone() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(_user!.uid).get();
    if (doc.exists && doc.data()?['phone'] != null) {
      setState(() {
        _currentPhone = doc.data()?['phone'];
        _phoneController.text = _currentPhone;
      });
    }
  }

  void _showPhoneEditSheet() {
    final TextEditingController newPhoneController = TextEditingController(text: _phoneController.text);
    final TextEditingController passwordController = TextEditingController();
    bool isPasswordVisible = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              left: 20, right: 20, top: 20
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Modifier le contact WhatsApp", 
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 20),

                // Champ pour le mot de passe (Validation de sécurité)
                TextField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: "Confirmez votre mot de passe",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setModalState(() => isPasswordVisible = !isPasswordVisible),
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // Champ pour le nouveau numéro
                TextField(
                  controller: newPhoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: "Nouveau numéro WhatsApp",
                    prefixIcon: Icon(Icons.phone_android),
                  ),
                ),
                const SizedBox(height: 25),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () async {
                    final String password = passwordController.text.trim();
                    final String newPhone = newPhoneController.text.trim();

                    if (password.isEmpty || newPhone.isEmpty) return;

                    try {
                      // 1. Re-authentification de l'utilisateur avec son mot de passe
                      AuthCredential credential = EmailAuthProvider.credential(
                        email: FirebaseAuth.instance.currentUser!.email!,
                        password: password,
                      );

                      await FirebaseAuth.instance.currentUser!.reauthenticateWithCredential(credential);

                      // 2. Si correct, on met à jour le numéro dans Firestore
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(FirebaseAuth.instance.currentUser!.uid)
                          .update({'phone': newPhone});

                      setState(() {
                        _phoneController.text = newPhone;
                      });

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Numéro mis à jour !"), backgroundColor: Colors.green),
                      );

                    } catch (e) {
                      // 3. Gestion de l'erreur si le mot de passe est faux
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Erreur"),
                          content: const Text("Mot de passe incorrect. Impossible de modifier le numéro."),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Réessayer", style: TextStyle(color: Colors.orangeAccent)),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                  child: const Text("CONFIRMER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  void _showOTPDialog(String verificationId, String newPhone) {
    final otpController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Vérification SMS"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Entrez le code envoyé au +212$newPhone"),
            const SizedBox(height: 10),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: "Code à 6 chiffres", border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          ElevatedButton(
            onPressed: () async {
              PhoneAuthCredential credential = PhoneAuthProvider.credential(
                verificationId: verificationId,
                smsCode: otpController.text.trim(),
              );

              try {
                // Liaison du numéro à Firebase Auth
                await _user?.updatePhoneNumber(credential);
                
                // Mise à jour dans Firestore
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(_user!.uid)
                    .update({'phone': '0$newPhone'});

                setState(() {
                  _phoneController.text = '0$newPhone';
                  _currentPhone = '0$newPhone';
                });

                if (mounted) {
                  Navigator.pop(context); 
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Numéro WhatsApp vérifié !")));
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Code invalide ou erreur de vérification.")));
              }
            },
            child: const Text("Valider"),
          ),
        ],
      ),
    );
  }



  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    try {
      // 1. Mise à jour du Nom (Firestore + Auth)
      String newName = _nameController.text.trim();
        if (newName.isNotEmpty && newName != _user?.displayName) {
          // Met à jour le profil d'authentification (ce que tu vois temporairement)
          await _user?.updateDisplayName(newName);
          
          // Met à jour ou crée le document dans Firestore (la source de vérité)
          await FirebaseFirestore.instance
              .collection('users')
              .doc(_user!.uid)
              .set({
                'displayName': newName,
                'email': _user!.email, // Optionnel : garde l'email à jour aussi
              }, SetOptions(merge: true)); // <--- CRUCIAL : évite l'erreur not-found
        }

      // 2. Mise à jour du Password
      if (_newPassController.text.isNotEmpty) {
        if (_oldPassController.text.isEmpty) {
          throw "Veuillez saisir votre ancien mot de passe pour le changer.";
        }
        AuthCredential credential = EmailAuthProvider.credential(
          email: _user!.email!,
          password: _oldPassController.text,
        );
        await _user!.reauthenticateWithCredential(credential);
        await _user!.updatePassword(_newPassController.text);
      }

      await _user?.reload(); // Force Firebase à mettre à jour les infos locales
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profil mis à jour !"))
        );
        
        // MODIFICATION ICI : On passe 'true' comme résultat du pop
        Navigator.pop(context, true); 
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e"))
      );
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Mon Profil", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.orangeAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.orangeAccent,
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 30),
                  _buildSectionCard(
                    title: "Informations personnelles",
                    children: [
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: "Nom d'utilisateur",
                          prefixIcon: Icon(Icons.person_outline),
                          border: InputBorder.none,
                        ),
                      ),
                      const Divider(),
                      TextField(
                        controller: _emailController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: "Email",
                          prefixIcon: Icon(Icons.alternate_email),
                          border: InputBorder.none,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildSectionCard(
                    title: "Contact WhatsApp",
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.phone, color: Colors.green),
                        title: Text(_phoneController.text.isEmpty ? "Ajouter un numéro" : _phoneController.text),
                        // CHANGEMENT : Plus de mention de SMS
                        subtitle: const Text("Sécurisé par votre mot de passe"), 
                        trailing: TextButton(
                          onPressed: _showPhoneEditSheet,
                          child: const Text("Modifier", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orangeAccent)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ExpansionTile(
                    title: const Text("Sécurité & Mot de passe", style: TextStyle(fontWeight: FontWeight.bold)),
                    leading: const Icon(Icons.lock_outline),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            TextField(controller: _oldPassController, obscureText: true, decoration: const InputDecoration(labelText: "Ancien mot de passe")),
                            TextField(controller: _newPassController, obscureText: true, decoration: const InputDecoration(labelText: "Nouveau mot de passe")),
                            Align(
                              alignment: Alignment.centerRight,
                              child: 
                              TextButton(
                                onPressed: () async {
                                  try {
                                    // 1. Appel du service pour envoyer l'email
                                    await AuthService().sendPasswordResetEmail(_user!.email!);
                                    
                                    // 2. Affichage du message de succès si le contexte est toujours valide
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text("Lien de réinitialisation envoyé ! Vérifiez votre boîte mail."),
                                          backgroundColor: Colors.green,
                                          duration: Duration(seconds: 4),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    // 3. Gestion d'une éventuelle erreur (ex: problème de connexion)
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text("Erreur : ${e.toString()}"),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: const Text(
                                  "Mot de passe oublié ?",
                                  style: TextStyle(color: Colors.orangeAccent),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: _updateProfile,
                    child: const Text("ENREGISTRER LES MODIFICATIONS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}