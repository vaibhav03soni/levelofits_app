import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../user_provider.dart';
import '../../../../ core/ theme/app_theme.dart';

class MealPlanScreen extends StatelessWidget {
  const MealPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final userData = userProvider.userData;
    final user = FirebaseAuth.instance.currentUser;
    
    // Simple BMR Calc (Mifflin-St Jeor)
    double weight = (userData?['weight'] ?? 70).toDouble();
    double height = (userData?['height'] ?? 175).toDouble();
    int age = (userData?['age'] ?? 25).toInt();
    String gender = userData?['gender'] ?? 'Male';
    String goal = userData?['goal'] ?? 'Stay Fit';

    double bmr;
    if (gender == 'Male') {
      bmr = 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      bmr = 10 * weight + 6.25 * height - 5 * age - 161;
    }

    double tdee = bmr * 1.375; 
    if (goal == 'Weight Loss') tdee -= 500;
    if (goal == 'Build Muscle') tdee += 300;

    int dailyTarget = tdee.round();
    int burned = 220; // Needs workout integration for real data

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        title: Text("Meal Plan", style: GoogleFonts.poppins(color: AppColors.textDark, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.textDark),
            onPressed: () => _addSampleMeal(context),
            tooltip: 'Add Sample Meal',
          )
        ],
      ),
      body: user == null 
          ? Center(child: Text("Please login to view your meal plan", style: GoogleFonts.poppins(color: Colors.grey)))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .collection('meals')
                  .where('date', isEqualTo: DateFormat('yyyy-MM-dd').format(DateTime.now()))
                  .snapshots(),
              builder: (context, snapshot) {
                int eaten = 0;
                List<DocumentSnapshot> meals = [];

                if (snapshot.hasData) {
                  meals = snapshot.data!.docs;
                  for (var doc in meals) {
                    eaten += (doc['calories'] as num).toInt();
                  }
                }

                int left = dailyTarget - eaten + burned;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Daily Progress Summary
                      _buildNutritionHeader(eaten, left, burned, dailyTarget),
                      const SizedBox(height: 32),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Today's Meals",
                              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                          if (meals.isEmpty) 
                            Text("No meals added", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Meal List from Firestore
                      if (meals.isEmpty)
                        _buildEmptyState(context),
                      
                      ...meals.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return _mealCard(
                          data['type'] ?? 'Meal',
                          data['name'] ?? 'Food',
                          "${data['calories']} kcal",
                          _getIconForType(data['type']),
                          _getColorForType(data['type']),
                          data['time'] ?? '',
                        );
                      }), // No toList() needed for spread iterable

                      const SizedBox(height: 24),
                      _buildAIConsultationBanner(),
                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        children: [
          Icon(Icons.restaurant_menu_rounded, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text("Track your calories", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text("Add your first meal to start tracking.", style: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 12)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _addSampleMeal(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryGreen,
              elevation: 0,
              side: const BorderSide(color: AppColors.primaryGreen),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Add Sample Meal"),
          )
        ],
      ),
    );
  }

  Future<void> _addSampleMeal(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Cycle through sample meals
    final meals = [
      {'type': 'Breakfast', 'name': 'Oatmeal & Berries', 'calories': 350, 'color': 'orange'},
      {'type': 'Lunch', 'name': 'Grilled Chicken Salad', 'calories': 450, 'color': 'green'},
      {'type': 'Snack', 'name': 'Apple & Almonds', 'calories': 150, 'color': 'red'},
      {'type': 'Dinner', 'name': 'Salmon & Veggies', 'calories': 500, 'color': 'blue'},
    ];
    final randomMeal = (meals..shuffle()).first;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('meals')
        .add({
      'type': randomMeal['type'],
      'name': randomMeal['name'],
      'calories': randomMeal['calories'],
      'time': DateFormat('hh:mm a').format(DateTime.now()),
      'date': DateFormat('yyyy-MM-dd').format(DateTime.now()), // For filtering
      'createdAt': FieldValue.serverTimestamp(),
    });
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Added ${randomMeal['name']}")));
    }
  }

  IconData _getIconForType(String? type) {
    switch (type) {
      case 'Breakfast': return Icons.wb_sunny_rounded;
      case 'Lunch': return Icons.wb_twilight_rounded;
      case 'Snack': return Icons.cookie_rounded; // Using cookie/apple replacement
      case 'Dinner': return Icons.nights_stay_rounded;
      default: return Icons.restaurant;
    }
  }

  Color _getColorForType(String? type) {
    switch (type) {
      case 'Breakfast': return const Color(0xFFFFA726);
      case 'Lunch': return const Color(0xFF2DB361);
      case 'Snack': return const Color(0xFFEF5350);
      case 'Dinner': return const Color(0xFF5C6BC0);
      default: return Colors.grey;
    }
  }

  Widget _buildNutritionHeader(int eaten, int left, int burned, int target) {
    // Calculate progress
    int total = eaten + left; // effectively dailyTarget + burned (roughly)
    double progress = target > 0 ? eaten / target : 0;
    if (progress > 1.0) progress = 1.0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 8))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _circularProgress(progress, "$eaten", "Eaten", AppColors.primaryGreen),
          _circularProgress(left > 0 ? left / total : 0, "${left < 0 ? 0 : left}", "Left", Colors.orange),
          _circularProgress(0.2, "$burned", "Burned", Colors.redAccent),
        ],
      ),
    );
  }

  Widget _circularProgress(double value, String amount, String label, Color color) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: 70,
              width: 70,
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: 8,
                backgroundColor: color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                strokeCap: StrokeCap.round,
              ),
            ),
            Text(amount, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark)),
          ],
        ),
        const SizedBox(height: 8),
        Text(label, style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  Widget _mealCard(String type, String name, String cal, IconData icon, Color color, String time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(type, style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(width: 8),
                    Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text(time, style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark)),
              ],
            ),
          ),
          Text(cal, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.grey[700])),
        ],
      ),
    );
  }

  Widget _buildAIConsultationBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primaryGreen.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "AI Dietician",
                  style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  "Get personalized meal suggestions",
                  style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.9), fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
        ],
      ),
    );
  }
}