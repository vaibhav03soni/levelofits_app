import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Sign Up
  Future<UserCredential> signUp(String email, String password, String fullName) async {
    try {
      // 1. Create user in Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password
      );

      // 2. Create user document in Firestore
      await _firestore.collection('users').doc(result.user!.uid).set({
        'uid': result.user!.uid,
        'fullName': fullName,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        // These will be updated in Complete Profile screen
        'age': null,
        'weight': null,
        'height': null,
        'gender': null,
        'goal': null,
      });

      return result;
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  // Update Profile Data (for CompleteProfileScreen)
  Future<void> updateUserProfile({
    required String gender,
    required int age,
    required double weight,
    required double height,
    required String goal,
  }) async {
    User? user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'gender': gender,
        'age': age,
        'weight': weight,
        'height': height,
        'goal': goal,
        'profileCompleted': true,
      });
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}