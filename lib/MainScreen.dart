import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // AJOUTÉ
import 'package:foster_adopt/AnnouncesPage.dart';
import 'package:foster_adopt/FavoritesPage.dart';
import 'package:foster_adopt/MyAnimalsPage.dart';
import 'package:foster_adopt/ProfilePage.dart'; 
import 'package:foster_adopt/LoginPage.dart'; // AJOUTÉ

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // Liste des écrans
  final List<Widget> _pages = [
    const AnnouncesPage(),
    const FavoritesPage(),
    const MyAnimalsPage(),
    const ProfilePage(),
  ];

  // LOGIQUE DE NAVIGATION AVEC BARRIÈRE DE CONNEXION
  void _onItemTapped(int index) {
    // Si c'est l'accueil (index 0), on y va direct
    if (index == 0) {
      setState(() {
        _selectedIndex = 0;
      });
      return;
    }

    // Pour tous les autres onglets (Favoris, Animaux, Messages, Profil)
    if (FirebaseAuth.instance.currentUser == null) {
      // Si pas connecté : on reste sur l'onglet actuel (souvent l'accueil)
      // et on affiche juste le Login par-dessus
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    } else {
      // Si connecté : on change normalement d'onglet
      setState(() {
        _selectedIndex = index;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
   //   bottomNavigationBar: BottomNavigationBar(
      bottomNavigationBar: Directionality(
        textDirection: TextDirection.ltr, // Force l'ordre de gauche à droite
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.orangeAccent,
          unselectedItemColor: Colors.grey,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped, // UTILISATION DE LA NOUVELLE LOGIQUE
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favoris'),
            BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Mes Animaux'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}