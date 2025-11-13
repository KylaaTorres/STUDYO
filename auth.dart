import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream for user state
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // LOGIN FUNCTION
  Future<String> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return "Logged In";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Login failed";
    } catch (e) {
      return "Error: $e";
    }
  }

  // SIGNUP FUNCTION + SAVE DATA TO FIRESTORE
  Future<String> signup({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user info to Firestore
      await _firestore.collection("users").doc(userCred.user!.uid).set({
        "uid": userCred.user!.uid,
        "email": email,
        "name": name,
        "createdAt": FieldValue.serverTimestamp(),
      });

      return "Signed Up Successfully";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Signup failed";
    } catch (e) {
      return "Error: $e";
    }
  }

  // LOGOUT FUNCTION
  Future<void> logout() async {
    await _auth.signOut();
  }
}
