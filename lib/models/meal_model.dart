import 'package:cloud_firestore/cloud_firestore.dart';

class MealModel {
  final String? id;
  final String type; // Breakfast, Lunch, Snack, Dinner
  final String name;
  final int calories;
  final String time; // Format: "hh:mm a"
  final String date; // Format: "yyyy-MM-dd"
  final DateTime? createdAt;

  MealModel({
    this.id,
    required this.type,
    required this.name,
    required this.calories,
    required this.time,
    required this.date,
    this.createdAt,
  });

  // Create MealModel from Firestore document
  factory MealModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return MealModel(
      id: doc.id,
      type: data['type'] ?? 'Meal',
      name: data['name'] ?? '',
      calories: data['calories'] ?? 0,
      time: data['time'] ?? '',
      date: data['date'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Convert MealModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'name': name,
      'calories': calories,
      'time': time,
      'date': date,
      'createdAt': createdAt != null 
          ? Timestamp.fromDate(createdAt!) 
          : FieldValue.serverTimestamp(),
    };
  }

  // Get color based on meal type
  String getColorName() {
    switch (type) {
      case 'Breakfast':
        return 'orange';
      case 'Lunch':
        return 'green';
      case 'Snack':
        return 'red';
      case 'Dinner':
        return 'blue';
      default:
        return 'grey';
    }
  }

  // Validate meal data
  bool isValid() {
    return type.isNotEmpty && 
           name.isNotEmpty && 
           calories > 0 && 
           time.isNotEmpty && 
           date.isNotEmpty;
  }

  // Copy with method
  MealModel copyWith({
    String? id,
    String? type,
    String? name,
    int? calories,
    String? time,
    String? date,
    DateTime? createdAt,
  }) {
    return MealModel(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      time: time ?? this.time,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'MealModel(type: $type, name: $name, calories: $calories, time: $time)';
  }
}
