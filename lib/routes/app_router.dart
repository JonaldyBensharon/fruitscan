import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../screens/result_screen.dart';
import '../screens/history_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/result', builder: (_, __) => const ResultScreen()),
    GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
  ],
);