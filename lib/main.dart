import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/providers/app_providers.dart';
import 'core/theme/app_theme.dart';
import 'services/local_storage_service.dart';
import 'services/notification_service.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/auth/presentation/auth_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize local storage
  await LocalStorageService.init();

  // Initialize notifications
  await NotificationService.init();

  // Firebase initialization would go here:
  // try {
  //   await Firebase.initializeApp(
  //     options: DefaultFirebaseOptions.currentPlatform,
  //   );
  // } catch (_) {
  //   debugPrint('Firebase not configured, running in offline mode');
  // }

  runApp(const ProviderScope(child: AiTaskPlannerApp()));
}

class AiTaskPlannerApp extends ConsumerWidget {
  const AiTaskPlannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'AI Task Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: LocalStorageService.hasCompletedOnboarding
          ? const AuthScreen()
          : const OnboardingScreen(),
    );
  }
}
