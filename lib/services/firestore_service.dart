import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/meal_model.dart';
import '../models/progress_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // ==================== USER OPERATIONS ====================

  /// Get user data
  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  /// Update user profile
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  /// Stream user data
  Stream<UserModel?> streamUserData(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  // ==================== MEAL OPERATIONS ====================

  /// Add a meal
  Future<String> addMeal(MealModel meal) async {
    if (currentUserId == null) throw Exception('User not logged in');
    
    try {
      DocumentReference ref = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('meals')
          .add(meal.toMap());
      return ref.id;
    } catch (e) {
      print('Error adding meal: $e');
      rethrow;
    }
  }

  /// Get meals for a specific date
  Future<List<MealModel>> getMealsForDate(String date) async {
    if (currentUserId == null) return [];

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('meals')
          .where('date', isEqualTo: date)
          .get();

      return snapshot.docs.map((doc) => MealModel.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting meals: $e');
      return [];
    }
  }

  /// Stream meals for a specific date
  Stream<List<MealModel>> streamMealsForDate(String date) {
    if (currentUserId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('meals')
        .where('date', isEqualTo: date)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => MealModel.fromFirestore(doc)).toList());
  }

  /// Delete a meal
  Future<void> deleteMeal(String mealId) async {
    if (currentUserId == null) throw Exception('User not logged in');

    try {
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('meals')
          .doc(mealId)
          .delete();
    } catch (e) {
      print('Error deleting meal: $e');
      rethrow;
    }
  }

  /// Get total calories for a date
  Future<int> getTotalCaloriesForDate(String date) async {
    List<MealModel> meals = await getMealsForDate(date);
    return meals.fold(0, (sum, meal) => sum + meal.calories);
  }

  // ==================== PROGRESS OPERATIONS ====================

  /// Add or update progress for a date
  Future<void> saveProgress(ProgressModel progress) async {
    if (currentUserId == null) throw Exception('User not logged in');

    try {
      // Check if progress for this date already exists
      QuerySnapshot existing = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('progress')
          .where('date', isEqualTo: progress.date)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        // Update existing
        await existing.docs.first.reference.update(progress.toMap());
      } else {
        // Create new
        await _firestore
            .collection('users')
            .doc(currentUserId)
            .collection('progress')
            .add(progress.toMap());
      }
    } catch (e) {
      print('Error saving progress: $e');
      rethrow;
    }
  }

  /// Get progress for a specific date
  Future<ProgressModel?> getProgressForDate(String date) async {
    if (currentUserId == null) return null;

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('progress')
          .where('date', isEqualTo: date)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return ProgressModel.fromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error getting progress: $e');
      return null;
    }
  }

  /// Get progress for a date range
  Future<List<ProgressModel>> getProgressRange(String startDate, String endDate) async {
    if (currentUserId == null) return [];

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('progress')
          .where('date', isGreaterThanOrEqualTo: startDate)
          .where('date', isLessThanOrEqualTo: endDate)
          .orderBy('date')
          .get();

      return snapshot.docs.map((doc) => ProgressModel.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting progress range: $e');
      return [];
    }
  }

  // ==================== SCHEDULE OPERATIONS ====================

  /// Add a workout/schedule item
  Future<String> addScheduleItem(Map<String, dynamic> scheduleData) async {
    if (currentUserId == null) throw Exception('User not logged in');

    try {
      DocumentReference ref = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('schedule')
          .add(scheduleData);
      return ref.id;
    } catch (e) {
      print('Error adding schedule: $e');
      rethrow;
    }
  }

  /// Get schedule for a specific date
  Stream<QuerySnapshot> streamScheduleForDate(String date) {
    if (currentUserId == null) return Stream.value(null as QuerySnapshot);

    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('schedule')
        .where('date', isEqualTo: date)
        .orderBy('time')
        .snapshots();
  }

  /// Delete a schedule item
  Future<void> deleteScheduleItem(String scheduleId) async {
    if (currentUserId == null) throw Exception('User not logged in');

    try {
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('schedule')
          .doc(scheduleId)
          .delete();
    } catch (e) {
      print('Error deleting schedule: $e');
      rethrow;
    }
  }

  // ==================== AI CHAT OPERATIONS ====================

  /// Add a chat message
  Future<String> addChatMessage(String text, bool isAi) async {
    if (currentUserId == null) throw Exception('User not logged in');

    try {
      DocumentReference ref = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('chat')
          .add({
        'text': text,
        'isAi': isAi,
        'timestamp': FieldValue.serverTimestamp(),
      });
      return ref.id;
    } catch (e) {
      print('Error adding chat message: $e');
      rethrow;
    }
  }

  /// Stream chat messages
  Stream<QuerySnapshot> streamChatMessages() {
    if (currentUserId == null) return Stream.value(null as QuerySnapshot);

    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('chat')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  /// Clear chat history
  Future<void> clearChatHistory() async {
    if (currentUserId == null) throw Exception('User not logged in');

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('chat')
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      print('Error clearing chat: $e');
      rethrow;
    }
  }

  // ==================== WELLNESS LIBRARY OPERATIONS ====================

  /// Get all wellness content
  Stream<QuerySnapshot> streamWellnessContent() {
    return _firestore.collection('wellness').snapshots();
  }

  /// Get wellness content by category
  Stream<QuerySnapshot> streamWellnessByCategory(String category) {
    return _firestore
        .collection('wellness')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  /// Add wellness content (admin function)
  Future<String> addWellnessContent(Map<String, dynamic> content) async {
    try {
      DocumentReference ref = await _firestore.collection('wellness').add(content);
      return ref.id;
    } catch (e) {
      print('Error adding wellness content: $e');
      rethrow;
    }
  }

  // ==================== UTILITY METHODS ====================

  /// Generic batch delete
  Future<void> batchDelete(String collection, List<String> docIds) async  {
    WriteBatch batch = _firestore.batch();
    
    for (String docId in docIds) {
      batch.delete(_firestore.collection(collection).doc(docId));
    }

    await batch.commit();
  }

  /// Check if document exists
  Future<bool> documentExists(String collection, String docId) async {
    DocumentSnapshot doc = await _firestore.collection(collection).doc(docId).get();
    return doc.exists;
  }
}
