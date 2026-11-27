import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

// This provider fetches the dashboard data from the Node.js backend
final dashboardDataProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ApiService();
  return await api.getDashboardData();
});