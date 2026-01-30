// Firebase Authentication Service
// Criador: Jackson Palhano Santos Gomes
// 
// INSTRUÇÕES DE CONFIGURAÇÃO DO FIREBASE:
// 
// 1. Criar projeto no Firebase Console (https://console.firebase.google.com)
// 2. Adicionar apps Android e iOS ao projeto
// 3. Baixar google-services.json (Android) e GoogleService-Info.plist (iOS)
// 4. Ativar Authentication no Firebase Console
// 5. Habilitar provedores: Email/Senha, Google, etc.
// 6. Adicionar dependências no pubspec.yaml:
//    firebase_core: ^2.24.0
//    firebase_auth: ^4.15.0
//    cloud_firestore: ^4.13.0
//    google_sign_in: ^6.1.6
// 7. Configurar SHA-1 no Firebase para autenticação Google (Android)

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Stream de estado de autenticação
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Usuário atual
  User? get currentUser => _auth.currentUser;

  // Registrar com Email e Senha
  Future<UserModel?> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Atualizar nome do usuário
      await credential.user?.updateDisplayName(name);

      // Criar documento do usuário no Firestore
      final userModel = UserModel(
        id: credential.user!.uid,
        name: name,
        email: email,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(credential.user!.uid).set(userModel.toJson());

      return userModel;
    } on FirebaseAuthException catch (e) {
      print('Erro no registro: ${e.message}');
      rethrow;
    }
  }

  // Login com Email e Senha
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Atualizar último login
      await _firestore.collection('users').doc(credential.user!.uid).update({
        'lastLoginAt': DateTime.now().toIso8601String(),
      });

      // Buscar dados do usuário
      final userDoc = await _firestore.collection('users').doc(credential.user!.uid).get();
      return UserModel.fromJson(userDoc.data()!);
    } on FirebaseAuthException catch (e) {
      print('Erro no login: ${e.message}');
      rethrow;
    }
  }

  // Login com Google
  Future<UserModel?> signInWithGoogle() async {
    try {
      // Acionar fluxo de autenticação
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      // Obter detalhes de autenticação
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Criar credencial
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Fazer login no Firebase
      final UserCredential userCredential = await _auth.signInWithCredential(credential);

      // Verificar se é novo usuário
      final userDoc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
      
      if (!userDoc.exists) {
        // Criar novo usuário
        final userModel = UserModel(
          id: userCredential.user!.uid,
          name: googleUser.displayName ?? 'Usuário',
          email: googleUser.email,
          photoUrl: googleUser.photoUrl,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        );
        await _firestore.collection('users').doc(userCredential.user!.uid).set(userModel.toJson());
        return userModel;
      } else {
        // Atualizar último login
        await _firestore.collection('users').doc(userCredential.user!.uid).update({
          'lastLoginAt': DateTime.now().toIso8601String(),
        });
        return UserModel.fromJson(userDoc.data()!);
      }
    } catch (e) {
      print('Erro no login com Google: $e');
      rethrow;
    }
  }

  // Logout
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  // Resetar senha
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      print('Erro ao resetar senha: ${e.message}');
      rethrow;
    }
  }

  // Atualizar perfil
  Future<void> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    final user = currentUser;
    if (user == null) return;

    if (displayName != null) {
      await user.updateDisplayName(displayName);
      await _firestore.collection('users').doc(user.uid).update({'name': displayName});
    }
    
    if (photoURL != null) {
      await user.updatePhotoURL(photoURL);
      await _firestore.collection('users').doc(user.uid).update({'photoUrl': photoURL});
    }
  }

  // Deletar conta
  Future<void> deleteAccount() async {
    final user = currentUser;
    if (user == null) return;

    // Deletar dados do Firestore
    await _firestore.collection('users').doc(user.uid).delete();
    
    // Deletar arquivos processados do usuário
    final audioFiles = await _firestore
        .collection('audio_files')
        .where('userId', isEqualTo: user.uid)
        .get();
    
    for (var doc in audioFiles.docs) {
      await doc.reference.delete();
    }

    // Deletar conta do Firebase Auth
    await user.delete();
  }
}
