import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../ core/ theme/app_theme.dart';

class WellnessLibraryScreen extends StatefulWidget {
  const WellnessLibraryScreen({super.key});

  @override
  State<WellnessLibraryScreen> createState() => _WellnessLibraryScreenState();
}

class _WellnessLibraryScreenState extends State<WellnessLibraryScreen> {
  final List<String> _categories = ["All", "Nutrition", "Workout", "Mindfulness", "Sleep"];
  int _selectedCategoryIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        title: Text(
          "Wellness Library",
          style: GoogleFonts.poppins(color: AppColors.textDark, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.textDark),
            onPressed: _seedData,
            tooltip: 'Seed Sample Data',
          )
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search articles, videos...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.primaryGreen),
                ),
              ),
            ),
          ),

          // Horizontal Categories
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                return _buildCategoryChip(index);
              },
            ),
          ),

          // Articles/Content List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('wellness').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text("Error loading content"));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                var docs = snapshot.data!.docs;
                
                // Client-side filtering for simplicity
                if (_selectedCategoryIndex != 0) {
                  String category = _categories[_selectedCategoryIndex];
                  docs = docs.where((doc) => doc['category'] == category).toList();
                }

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.library_books_outlined, size: 60, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text(
                          "No content found for this category.",
                          style: GoogleFonts.poppins(color: Colors.grey[600]),
                        ),
                        TextButton(
                          onPressed: _seedData,
                          child: const Text("Tap to Seed Sample Data"),
                        )
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    return _buildArticleCard(
                      data['title'] ?? 'No Title',
                      data['subtitle'] ?? '',
                      data['imageUrl'] ?? 'https://via.placeholder.com/150',
                      _getColorForCategory(data['category'] ?? ''),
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

  Future<void> _seedData() async {
    final collection = FirebaseFirestore.instance.collection('wellness');
    final snapshot = await collection.limit(1).get();
    
    if (snapshot.docs.isNotEmpty) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data already seeded")));
      return;
    }

    await collection.add({
      'title': "5 Tips for Better Sleep",
      'subtitle': "8 min read • Mindfulness",
      'imageUrl': "https://images.unsplash.com/photo-1511295742364-917e70351634?q=80&w=500",
      'category': "Sleep"
    });
    
    await collection.add({
      'title': "High Protein Breakfasts",
      'subtitle': "12 min read • Nutrition",
      'imageUrl': "https://images.unsplash.com/photo-149485981460c-38d02388e1c5?q=80&w=500",
      'category': "Nutrition"
    });

    await collection.add({
      'title': "Yoga for Beginners",
      'subtitle': "15 min video • Workout",
      'imageUrl': "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=500",
      'category': "Workout"
    });

    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sample data added")));
  }

  Color _getColorForCategory(String category) {
    switch (category) {
      case 'Nutrition': return AppColors.primaryGreen;
      case 'Workout': return const Color(0xFFFFA726);
      case 'Sleep': return const Color(0xFF5C6BC0);
      case 'Mindfulness': return const Color(0xFFAB47BC);
      default: return Colors.grey;
    }
  }

  Widget _buildCategoryChip(int index) {
    bool isSelected = _selectedCategoryIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategoryIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isSelected ? Colors.transparent : Colors.grey[200]!),
          boxShadow: isSelected 
             ? [BoxShadow(color: AppColors.primaryGreen.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] 
             : [],
        ),
        child: Center(
          child: Text(
            _categories[index],
            style: GoogleFonts.poppins(
              color: isSelected ? Colors.white : Colors.grey[700],
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArticleCard(String title, String subtitle, String imageUrl, Color tagColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Container
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Stack(
              children: [
                Image.network(
                  imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(height: 180, color: Colors.grey[200], child: const Center(child: Icon(Icons.image_not_supported, color: Colors.grey))),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.bookmark_border_rounded, size: 20, color: AppColors.textDark),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: tagColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        subtitle.split('•').last.trim(), // Assuming format "Time • Category"
                        style: TextStyle(color: tagColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      subtitle.split('•').first.trim(),
                      style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark, height: 1.3),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text("Read More", style: GoogleFonts.poppins(color: AppColors.primaryGreen, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.primaryGreen),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}