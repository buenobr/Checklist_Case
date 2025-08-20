// IMPORTANTE:
// 1. Renomeie este arquivo de "MODIFIQUE_auth_service.dart" para "auth_service.dart".
// 2. Insira o seu próprio "clientId" do Google Sign-In para a web na linha indicada abaixo.

import 'package:checklist/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  GoogleSignIn get _googleSignIn {
    if (kIsWeb) {
      return GoogleSignIn(
        // --- INSTRUÇÃO ---
        // COLOQUE O SEU CLIENT ID PARA A WEB AQUI DENTRO DAS ASPAS
        clientId: 'SEU_CLIENT_ID_AQUI.apps.googleusercontent.com',
      );
    }
    return GoogleSignIn();
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  Future<bool> doesUserExistInFirestore() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return false;
    final doc = await _firestore.collection('users').doc(currentUser.uid).get();
    return doc.exists;
  }

  Future<void> finishUserProfile({required String displayName}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userRef = _firestore.collection('users').doc(user.uid);
    await userRef.set({
      'uid': user.uid,
      'email': user.email,
      'displayName': displayName,
      'photoURL': user.photoURL,
      'createdAt': FieldValue.serverTimestamp(),
      'role': 'user',
    });
  }

  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      return userCredential.user;
    } catch (e) {
      return null;
    }
  }

  Future<String?> createUserWithEmailAndPassword(
      {required String email, required String password}) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return "Sucesso";
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return 'A senha fornecida é muito fraca.';
      } else if (e.code == 'email-already-in-use') {
        return 'Este e-mail já está em uso.';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signInWithEmailAndPassword(
      {required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return "Sucesso";
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        return 'E-mail ou senha inválidos.';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<UserModel?> getUserData() async {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) return null;
    try {
      final docSnapshot =
          await _firestore.collection('users').doc(currentUser.uid).get();
      if (docSnapshot.exists) {
        return UserModel.fromFirestore(docSnapshot);
      }
    } catch (e) {
      return null;
    }
    return null;
  }
}