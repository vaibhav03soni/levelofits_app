import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../user_provider.dart';

class HealthInsightScreen extends StatelessWidget {
  const HealthInsightScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final userData = userProvider.userData;

    double weight = (userData?['weight'] ?? 70).toDouble();
    double heightCm = (userData?['height'] ?? 175).toDouble();
    double heightM = heightCm / 100;
    
    // BMI Calculation
    double bmi = weight / (heightM * heightM);
    String bmiString = bmi.toStringAsFixed(1);
    
    String status;
    Color statusColor;
    if (bmi < 18.5) {
      status = "Underweight";
      statusColor = Colors.orange;
    } else if (bmi < 25) {
      status = "Healthy";
      statusColor = Colors.green;
    } else if (bmi < 30) {
      status = "Overweight";
      statusColor = Colors.orange;
    } else {
      status = "Obese";
      statusColor = Colors.red;
    }

    // Rough BMR Calc
    int age = (userData?['age'] ?? 25).toInt();
    double bmr = 10 * weight + 6.25 * heightCm - 5 * age + 5; // Simplified (Male default)

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF9),
      appBar: AppBar(
        title: const Text("Health Insights", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Body Composition", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            // 2x2 Grid for Metrics
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              children: [
                _insightCard("BMI", bmiString, status, Icons.speed, statusColor),
                _insightCard("Weight", "$weight kg", "Current", Icons.monitor_weight_outlined, Colors.blue),
                _insightCard("Height", "${heightCm.toInt()} cm", "Static", Icons.height, Colors.teal),
                _insightCard("BMR (Est)", "${bmr.toInt()}", "kcal/day", Icons.bolt, Colors.purple),
              ],
            ),

            const SizedBox(height: 30),
            const Text("AI Health Analysis", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            // AI Analysis Card
            _buildAnalysisBox(status, bmi),
          ],
        ),
      ),
    );
  }

  Widget _insightCard(String title, String val, String sub, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 5),
          Text(sub, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAnalysisBox(String status, double bmi) {
    String message;
    if (status == "Healthy") {
      message = "Great job! Your BMI is within the healthy range. Maintain your balanced diet and regular exercise to stay fit.";
    } else if (status == "Underweight") {
      message = "Your BMI indicates you are underweight. Consider increasing your caloric intake with nutrient-rich foods and strength training.";
    } else {
      message = "Your BMI is higher than the recommended range. Focus on a balanced diet and consistent cardio to reach your goals.";
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2DB361).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2DB361).withOpacity(0.3)),
      ),
      child: Text(
        message,
        style: const TextStyle(height: 1.5, color: Color(0xFF1B5E20)),
      ),
    );
  }
}