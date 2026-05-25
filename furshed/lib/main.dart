import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'models/schedule_target.dart';
import 'screens/search_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/combined_schedule_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru', null);
  runApp(const ScheduleApp());
}

class ScheduleApp extends StatelessWidget {
  const ScheduleApp({super.key});

  static final _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const SearchScreen(),
        routes: [
          GoRoute(
            path: 'schedule/:type/:id',
            builder: (context, state) => ScheduleScreen(
              type: state.pathParameters['type']!,
              id: Uri.decodeComponent(state.pathParameters['id']!),
              name: state.queryParameters['name'] ?? '',
            ),
          ),
          GoRoute(
            path: 'combined',
            builder: (context, state) => CombinedScheduleScreen(
              targets: state.extra as List<ScheduleTarget>,
            ),
          ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Расписание ФА',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF007AFF),
          surface: Colors.white,
          onSurface: Colors.black,
          surfaceContainerLow: Color(0xFFF2F2F7),
          surfaceContainerHighest: Color(0xFFF2F2F7),
          primaryContainer: Color(0xFFE3F0FF),
          onPrimaryContainer: Color(0xFF007AFF),
          tertiaryContainer: Color(0xFFE8F5E9),
          onTertiaryContainer: Color(0xFF34C759),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F2F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          scrolledUnderElevation: 0.5,
          shadowColor: Color(0x22000000),
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      routerConfig: _router,
    );
  }
}
