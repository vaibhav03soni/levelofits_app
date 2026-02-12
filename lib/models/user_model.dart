import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final int? age;
  final double? weight;
  final double? height;
  final String? gender;
  final String? goal;
  final bool? profileCompleted;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    this.age,
    this.weight,
    this.height,
    this.gender,
    this.goal,
    this.profileCompleted,
    this.createdAt,
  });

  // Create UserModel from Firestore document
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      age: data['age'],
      weight: data['weight']?.toDouble(),
      height: data['height']?.toDouble(),
      gender: data['gender'],
      goal: data['goal'],
      profileCompleted: data['profileCompleted'] ?? false,
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as Timestamp).toDate() 
          : null,
    );
  }

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'age': age,
      'weight': weight,
      'height': height,
      'gender': gender,
      'goal': goal,
      'profileCompleted': profileCompleted,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }

  // Calculate BMI
  double? getBMI() {
    if (weight != null && height != null && height! > 0) {
      double heightInMeters = height! / 100;
      return weight! / (heightInMeters * heightInMeters);
    }
    return null;
  }

  // Calculate BMR (Basal Metabolic Rate)
  double? getBMR() {
    if (weight != null && height != null && age != null) {
      if (gender == 'Male') {
        return 10 * weight! + 6.25 * height! - 5 * age! + 5;
      } else {
        return 10 * weight! + 6.25 * height! - 5 * age! - 161;
      }
    }
    return null;
  }

  // Copy with method for creating modified copies
  UserModel copyWith({
    String? uid,
    String? email,
    String? fullName,
    int? age,
    double? weight,
    double? height,
    String? gender,
    String? goal,
    bool? profileCompleted,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      gender: gender ?? this.gender,
      goal: goal ?? this.goal,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
