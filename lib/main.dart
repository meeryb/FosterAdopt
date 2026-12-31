import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:foster_adopt/l10n/app_localizations.dart';
import 'firebase_options.dart'; 
import 'MainScreen.dart';

// 1. DÉCLARATION GLOBALE (Sans le "_" pour être accessible depuis ProfilePage)
final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('fr'));

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const FosterAdoptApp());
}

class FosterAdoptApp extends StatelessWidget {
  const FosterAdoptApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. LE BUILDER QUI ÉCOUTE LE CHANGEMENT DE LANGUE
    return ValueListenableBuilder<Locale>(
      valueListenable: localeNotifier,
      builder: (context, currentLocale, child) {
        return MaterialApp(
          title: 'Foster & Adopt',
          debugShowCheckedModeBanner: false,
          locale: currentLocale, // Langue dynamique
          supportedLocales: const [
            Locale('en'),
            Locale('fr'),
            Locale('ar'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // --- AJOUT DU BUILDER POUR RÉDUIRE LA TAILLE GLOBALE ---
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                // Réduit la taille du texte à 90% (tu peux tester 0.85 si c'est encore trop grand)
                textScaler: const TextScaler.linear(0.9), 
              ),
              child: child!,
            );
          },
          home: const MainScreen(),
        ); // Fin de MaterialApp
      },
    );
  }
}