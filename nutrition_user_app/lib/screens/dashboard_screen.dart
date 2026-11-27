import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardDataProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6), // Soft background
      body: SafeArea(
        child: dashboardAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
          data: (data) {
            final goals = data['goals'];
            final todayLog = data['todayLog'];
            final String userName = data['userName']; // <-- 1. Extract the user's name here

            // Temporary hardcoded "Eaten" values until we build the "Add Meal" feature
            final int eatenCalories = 3000; 
            final int targetCalories = goals['target_calories'];
            final int caloriesBurned = todayLog['calories_burned'] ?? 0;
            
            // Calculation: (Eaten - Burned) vs Target
            final int netCalories = eatenCalories - caloriesBurned;
            final int difference = netCalories - targetCalories;
            final bool isOver = difference > 0;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Header ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 20,
                            backgroundImage: NetworkImage('https://i.pravatar.cc/100'), // Placeholder
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 2. Replace 'Hi, Emily' with the dynamic userName
                              Text('Hi, $userName', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              Text('Welcome Back', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_none, color: Colors.black),
                        onPressed: () {},
                      )
                    ],
                  ),
                  const SizedBox(height: 24),

                  // --- Title ---
                  const Text(
                    "Today's Nutrition\nOverview",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 1.2),
                  ),
                  const SizedBox(height: 16),

                  // --- Search Bar ---
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        icon: Icon(Icons.search),
                        hintText: 'Search Recipes..',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- Big Calorie Text ---
                  Text('Eaten $eatenCalories', style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${difference.abs()}',
                        style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, height: 1),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          isOver ? 'kcal over' : 'kcal left',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // --- Burned Text & Progress Bar ---
                  Text('Burned $caloriesBurned', style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: eatenCalories / targetCalories,
                      minHeight: 12,
                      backgroundColor: Colors.grey[300],
                      color: isOver ? Colors.red : const Color(0xFF4CAF50), // Green if under, red if over
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // --- See Stats Button ---
                  Center(
                    child: TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.black),
                      label: const Text('See Stats', style: TextStyle(color: Colors.black)),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                  ),
                  const Spacer(),

                  // --- Macros Row ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _MacroCard(
                        title: 'Carbs',
                        current: 271, 
                        target: goals['target_carbs'],
                        color: Colors.redAccent,
                      ),
                      _MacroCard(
                        title: 'Protein',
                        current: 202, 
                        target: goals['target_protein'],
                        color: Colors.blue,
                      ),
                      _MacroCard(
                        title: 'Fat',
                        current: 169, 
                        target: goals['target_fat'],
                        color: Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// --- Custom Widget for the Macro Cards ---
class _MacroCard extends StatelessWidget {
  final String title;
  final int current;
  final int target;
  final Color color;

  const _MacroCard({
    required this.title,
    required this.current,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text('$current / ${target}g', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: current / target,
              minHeight: 6,
              backgroundColor: Colors.grey[200],
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}