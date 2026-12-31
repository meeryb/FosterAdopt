import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Créer un compte avec Nom d'utilisateur
  Future<User?> registerWithEmail(String email, String password, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      
      User? user = result.user;

      if (user != null) {
        // On met à jour le profil Firebase avec le nom choisi
        await user.updateDisplayName(name);
        
        // On force le rechargement pour que le changement soit pris en compte immédiatement
        await user.reload();
        
        // On retourne l'utilisateur à jour
        return _auth.currentUser;
      }
      return user;
    } catch (e) {
      print("DEBUG FIREBASE: $e"); 
      return null;
    }
  }

  Future<void> verifyPhone(String phone, {
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    // On nettoie le numéro (enlève le 0 au début si présent)
    String cleanPhone = phone.trim();
    if (cleanPhone.startsWith('0')) {
      cleanPhone = cleanPhone.substring(1);
    }
    
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: '+212$cleanPhone',
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Sur certains Android, le code est saisi automatiquement
        await FirebaseAuth.instance.currentUser?.updatePhoneNumber(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        onError(e.message ?? "Erreur de vérification");
      },
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  // Se connecter
  Future<User?> loginWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return result.user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }
  Future<void> sendPasswordResetEmail(String email) async {
  try {
    await _auth.sendPasswordResetEmail(email: email);
  } catch (e) {
    print("Erreur Reset Password: $e");
    rethrow; // On renvoie l'erreur pour la gérer dans l'interface
  }
}

  // Se déconnecter
  Future<void> signOut() async {
    await _auth.signOut();
  }
}