import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';
import '../services/api_service.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardDataProvider);

    return dashboardAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (data) {
        final goals = data['goals'];
        final todayLog = data['todayLog'];
        final String userName = data['userName'];

        // Dynamic values
        final int targetCalories = goals['target_calories'];
        final int caloriesBurned = todayLog['calories_burned'] ?? 0;
        final int waterConsumed = todayLog['water_consumed_ml'] ?? 0; // In ML
        
        // Hardcoded Eaten for now (will be dynamic when we add meal logging)
        final int eatenCalories = 3000; 

        final int netCalories = eatenCalories - caloriesBurned;
        final int difference = netCalories - targetCalories;
        final bool isOver = difference > 0;

        return SingleChildScrollView(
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
                        backgroundImage: NetworkImage('https://i.pravatar.cc/100'),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                  color: isOver ? Colors.red : const Color(0xFF4CAF50),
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
              const SizedBox(height: 24),

              // --- Macros Row ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MacroCard(title: 'Carbs', current: 271, target: goals['target_carbs'], color: Colors.redAccent),
                  _MacroCard(title: 'Protein', current: 202, target: goals['target_protein'], color: Colors.blue),
                  _MacroCard(title: 'Fat', current: 169, target: goals['target_fat'], color: Colors.orange),
                ],
              ),
              const SizedBox(height: 24),

              // --- NEW: Water Intake Card ---
              _WaterTrackerCard(currentWaterMl: waterConsumed, ref: ref),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

// --- Custom Widget for the Macro Cards ---
class _MacroCard extends StatelessWidget {
  final String title;
  final int current;
  final int target;
  final Color color;

  const _MacroCard({required this.title, required this.current, required this.target, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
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

// --- NEW: Water Tracker Card Widget ---
class _WaterTrackerCard extends StatelessWidget {
  final int currentWaterMl;
  final WidgetRef ref;

  const _WaterTrackerCard({required this.currentWaterMl, required this.ref});

  @override
  Widget build(BuildContext context) {
    final int targetWaterMl = 5000; // Hardcoded 5L for now
    final int glasses = currentWaterMl ~/ 250; // 1 glass = 250ml
    final int targetGlasses = targetWaterMl ~/ 250; // 20 glasses

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$glasses of $targetGlasses glasses consumed', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${(currentWaterMl / 1000).toStringAsFixed(1)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
                      const Text(' L / 5 L', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
              const Icon(Icons.local_drink, color: Colors.blue, size: 32),
            ],
          ),
          const SizedBox(height: 16),
          // Water Glasses row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (index) {
              // Logic to fill up to 5 visual glasses based on percentage
              final isFilled = (currentWaterMl / targetWaterMl) * 5 > index;
              return Icon(
                Icons.local_drink,
                size: 40,
                color: isFilled ? Colors.blue.withOpacity(0.5) : Colors.grey[200],
              );
            }),
          ),
          const SizedBox(height: 16),
          // Add Water Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                try {
                  await ApiService().updateWater(currentWaterMl + 250);
                  ref.invalidate(dashboardDataProvider); // Refresh the screen!
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.withOpacity(0.1),
                elevation: 0,
                foregroundColor: Colors.blue,
              ),
              child: const Text('+ Add 250ml Water'),
            ),
          )
        ],
      ),
    );
  }
}