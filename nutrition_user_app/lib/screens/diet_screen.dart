import 'package:flutter/material.dart';

class DietScreen extends StatelessWidget {
  const DietScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text('Nutrition Intake', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // Top Progress Bar Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Consumed today', style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('530', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                    Text(' / 2,500 Cal', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: const LinearProgressIndicator(value: 0.2, minHeight: 8, color: Colors.green, backgroundColor: Color(0xFFE0E0E0)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2x2 Grid for Macros
          Row(
            children: [
              Expanded(child: _DietMacroCard(title: 'Calories', value: '856', unit: 'Cal', color: Colors.cyan, progress: 0.8)),
              const SizedBox(width: 16),
              Expanded(child: _DietMacroCard(title: 'Protein', value: '128', unit: 'Cal', color: Colors.orange, progress: 0.6)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _DietMacroCard(title: 'Carbs', value: '173', unit: 'Cal', color: Colors.amber, progress: 0.4)),
              const SizedBox(width: 16),
              Expanded(child: _DietMacroCard(title: 'Calories', value: '199', unit: 'Cal', color: Colors.deepPurple, progress: 0.9)),
            ],
          ),
          const SizedBox(height: 24),

          // Add Meals Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B4EFF), // Purple from your image
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('+ Add Meals', style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 40),

          // Water Intake Title (The actual tracker is on the Home screen)
          const Text('Water Intake', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
             child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('3 of 6 glasses consumed', style: TextStyle(color: Colors.grey[600])),
                  const Icon(Icons.local_drink, color: Colors.blue),
                ],
             ),
          )
        ],
      ),
    );
  }
}

// Circular Macro Card
class _DietMacroCard extends StatelessWidget {
  final String title, value, unit;
  final Color color;
  final double progress;

  const _DietMacroCard({required this.title, required this.value, required this.unit, required this.color, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          SizedBox(
            width: 50, height: 50,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(value: progress, color: color, backgroundColor: color.withOpacity(0.1), strokeWidth: 6),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
                  Text(unit, style: TextStyle(fontSize: 12, color: color)),
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}