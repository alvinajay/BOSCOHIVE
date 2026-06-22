import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Sign up with college email
  Future<String?> signUp(String email, String password) async {
    // Only allow college email — change this to your college domain
    if (!email.endsWith('@dbit.in')) {
      return 'Only college email IDs are allowed';
    }
    try {
      await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      return null; // null means success
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Login
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Save user details after onboarding
  Future<void> saveUserDetails({
    required String username,
    required int sem,
    required String division,
  }) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('users').doc(uid).set({
      'email': _auth.currentUser!.email,
      'username': username,
      'sem': sem,
      'division': division,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Check if user has completed onboarding
  Future<bool> hasCompletedOnboarding() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists;
  }

  void signOut() => _auth.signOut();
}