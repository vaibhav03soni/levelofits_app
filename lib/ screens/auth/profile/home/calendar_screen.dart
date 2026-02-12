import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../ core/ theme/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int _selectedDayIndex = 0; // 0 represents today
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final selectedDateString = DateFormat('yyyy-MM-dd').format(_selectedDate);

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        title: Text("Schedule", style: GoogleFonts.poppins(color: AppColors.textDark, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.textDark),
            onPressed: () => _addSampleSchedule(context),
            tooltip: 'Add Workout Session',
          )
        ],
      ),
      body: Column(
        children: [
          _buildDateHeader(),
          const SizedBox(height: 20),
          _buildHorizontalCalendar(),
          const SizedBox(height: 24),
          Expanded(
            child: user == null
                ? Center(child: Text("Please login to view schedule", style: GoogleFonts.poppins(color: Colors.grey)))
                : StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('schedule')
                        .where('date', isEqualTo: selectedDateString) // Filter by date if needed, currently assumes all
                        .orderBy('time')
                        .snapshots(),
                    builder: (context, snapshot) {
                      // Note: If you want to show all future tasks regardless of date selected, remove the .where clause above
                      // For this polished version, let's assume we show tasks for the selected date or just all tasks for now 
                      // to keep it simple as the original code didn't strictly filter by the horizontal calendar selection 
                      // but typically a calendar screen should. I'll stick to the original stream behavior (all tasks) 
                      // or add client-side filtering if preferred. 
                      // Let's use the original stream but maybe assume it fetches everything for the week.
                      // Actually, let's filter purely by the collection 'schedule' as before but sort them nice.
                      
                      if (snapshot.hasError) return const Center(child: Text("Error loading schedule"));
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                      final tasks = snapshot.data!.docs;

                      if (tasks.isEmpty) {
                         return _buildEmptyState();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final data = tasks[index].data() as Map<String, dynamic>;
                          return _scheduleItem(
                            data['time'] ?? '00:00',
                            data['title'] ?? 'Workout',
                            data['duration'] ?? '30 mins',
                            _getColor(data['color'] ?? 'orange'),
                            isLast: index == tasks.length - 1,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(_selectedDate),
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              Text(
                "Today, ${DateFormat('d MMM').format(DateTime.now())}",
                style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: const Icon(Icons.calendar_today_rounded, color: AppColors.primaryGreen, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalCalendar() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 14, // Next 2 weeks
        itemBuilder: (context, index) {
          bool isSelected = _selectedDayIndex == index;
          DateTime date = DateTime.now().add(Duration(days: index));
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDayIndex = index;
                _selectedDate = date;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 64,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryGreen : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? Colors.transparent : Colors.grey[200]!),
                boxShadow: isSelected 
                  ? [BoxShadow(color: AppColors.primaryGreen.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))] 
                  : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('d').format(date),
                    style: GoogleFonts.poppins(
                      color: isSelected ? Colors.white : AppColors.textDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('E').format(date),
                    style: GoogleFonts.poppins(
                      color: isSelected ? Colors.white.withOpacity(0.8) : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 120,
            width: 120,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.event_note_rounded, size: 48, color: Colors.grey[400]),
          ),
          const SizedBox(height: 24),
          Text(
            "No workouts scheduled",
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[700]),
          ),
          const SizedBox(height: 8),
          Text(
            "Take a rest day or plan a new session!",
            style: GoogleFonts.poppins(color: Colors.grey[400]),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _addSampleSchedule(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryGreen,
              elevation: 0,
              side: const BorderSide(color: AppColors.primaryGreen),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Plan Workout"),
          ),
        ],
      ),
    );
  }

  Widget _scheduleItem(String time, String title, String duration, Color color, {bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline
          SizedBox(
            width: 50,
            child: Column(
              children: [
                Text(
                  time,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textDark, fontSize: 13),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.only(top: 8, bottom: 8),
                      color: Colors.grey[200],
                    ),
                  ),
              ],
            ),
          ),
          
          // Card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                ],
                border: Border(left: BorderSide(color: color, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          duration,
                          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.video_camera_front_outlined, size: 16, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text("Zoom Meeting", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addSampleSchedule(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Use current selected date or fallback to today if null
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('schedule')
        .add({
      'title': 'New Workout Session',
      'time': DateFormat('HH:mm').format(DateTime.now()), // 24h format for sorting usually better, but keeping simple
      'duration': '45 mins',
      'color': 'green',
      'date': dateStr, // Add date field to enable filtering later
      'createdAt': FieldValue.serverTimestamp(),
    });
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sample workout added")));
    }
  }

  Color _getColor(String colorName) {
    switch (colorName) {
      case 'orange': return Colors.orange;
      case 'red': return AppColors.errorRed;
      case 'green': return AppColors.primaryGreen;
      case 'blue': return Colors.blue;
      default: return Colors.orange;
    }
  }
}