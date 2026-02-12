import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProvider with ChangeNotifier {
  // 1. State Variables
  int _currentTabIndex = 0;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  // 2. Getters (so screens can read data)
  int get currentTabIndex => _currentTabIndex;
  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;

  // 3. Constructor: Load data immediately when app starts
  UserProvider() {
    loadUserData();
  }

  // 4. Function to change Bottom Nav Tab
  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners(); // Tells the UI to rebuild
  }

  // 5. Function to Fetch User Data from Firestore
  Future<void> loadUserData() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          _userData = doc.data() as Map<String, dynamic>;
        }
      } catch (e) {
        print("Error loading user data: $e");
      }
    }

    _isLoading = false;
    notifyListeners(); // Updates the UI (e.g., changes "Hello, User" to "Hello, Alex")
  }
}