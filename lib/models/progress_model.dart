import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressModel {
  final String? id;
  final String date; // Format: "yyyy-MM-dd"
  final int? steps;
  final double? weight;
  final String? sleepDuration; // Format: "7h 20m"
  final int? heartRate; // bpm
  final double? activityLevel; // 0-100 percentage
  final double? hydration; // liters
  final int? caloriesBurned;
  final DateTime? createdAt;

  ProgressModel({
    this.id,
    required this.date,
    this.steps,
    this.weight,
    this.sleepDuration,
    this.heartRate,
    this.activityLevel,
    this.hydration,
    this.caloriesBurned,
    this.createdAt,
  });

  // Create ProgressModel from Firestore document
  factory ProgressModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ProgressModel(
      id: doc.id,
      date: data['date'] ?? '',
      steps: data['steps'],
      weight: data['weight']?.toDouble(),
      sleepDuration: data['sleepDuration'],
      heartRate: data['heartRate'],
      activityLevel: data['activityLevel']?.toDouble(),
      hydration: data['hydration']?.toDouble(),
      caloriesBurned: data['caloriesBurned'],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Convert ProgressModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'steps': steps,
      'weight': weight,
      'sleepDuration': sleepDuration,
      'heartRate': heartRate,
      'activityLevel': activityLevel,
      'hydration': hydration,
      'caloriesBurned': caloriesBurned,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  // Get activity percentage (for charts)
  double getActivityPercentage() {
    return activityLevel ?? 0.0;
  }

  // Check if daily step goal is met (assuming 10,000 steps)
  bool isStepGoalMet({int goal = 10000}) {
    return steps != null && steps! >= goal;
  }

  // Get hydration percentage (assuming 2.5L goal)
  double getHydrationPercentage({double goal = 2.5}) {
    if (hydration == null || goal == 0) return 0.0;
    return (hydration! / goal) * 100;
  }

  // Validate progress data
  bool isValid() {
    return date.isNotEmpty;
  }

  // Copy with method
  ProgressModel copyWith({
    String? id,
    String? date,
    int? steps,
    double? weight,
    String? sleepDuration,
    int? heartRate,
    double? activityLevel,
    double? hydration,
    int? caloriesBurned,
    DateTime? createdAt,
  }) {
    return ProgressModel(
      id: id ?? this.id,
      date: date ?? this.date,
      steps: steps ?? this.steps,
      weight: weight ?? this.weight,
      sleepDuration: sleepDuration ?? this.sleepDuration,
      heartRate: heartRate ?? this.heartRate,
      activityLevel: activityLevel ?? this.activityLevel,
      hydration: hydration ?? this.hydration,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'ProgressModel(date: $date, steps: $steps, weight: $weight, activityLevel: $activityLevel)';
  }
}
