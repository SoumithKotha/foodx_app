import 'package:flutter/material.dart';
import '../categories.dart';
import 'workers_list_page.dart';

class SubCategoryPage extends StatelessWidget {
  final String category;

  const SubCategoryPage({super.key, required this.category});

  static const Color gold = Color(0xFFFFD54F);
  static const Color darkBg = Color(0xFF0F0F0F);
  static const Color cardBg = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    final services = categories[category]!;

    return Scaffold(
      backgroundColor: darkBg, // ✅ SAME AS MAIN THEME
      appBar: AppBar(
        title: Text(category),
        backgroundColor: Colors.black,
        foregroundColor: gold,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: services.map((service) {
          return Card(
            color: cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: gold),
            ),
            child: ListTile(
              title: Text(
                service,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: gold,
                size: 18,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkersListPage(
                      category: category,
                      service: service,
                    ),
                  ),
                );
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}