import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'models/schedule_target.dart';
import 'screens/search_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/combined_schedule_screen.dart';
import 'services/prefs_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru', null);
  final lastTarget = await PrefsService.loadLastTarget();
  runApp(ScheduleApp(initialTarget: lastTarget));
}

class ScheduleApp extends StatelessWidget {
  final ({String type, String id, String name})? initialTarget;

  const ScheduleApp({super.key, this.initialTarget});

  GoRouter _buildRouter() {
    final t = initialTarget;
    final initialLocation = t != null
        ? '/schedule/${t.type}/${Uri.encodeComponent(t.id)}?name=${Uri.encodeComponent(t.name)}'
        : '/';

    return GoRouter(
      initialLocation: initialLocation,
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
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ruz',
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
      routerConfig: _buildRouter(),
    );
  }
}
