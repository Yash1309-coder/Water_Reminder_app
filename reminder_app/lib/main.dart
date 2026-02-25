import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'providers/hydration_provider.dart';
import 'screens/onboarding/welcome_screen.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  final storage = StorageService();
  await storage.init();
  final notifications = NotificationService();
  await notifications.init();

  runApp(HydrationApp(storage: storage, notifications: notifications));
}

class HydrationApp extends StatelessWidget {
  final StorageService storage;
  final NotificationService notifications;

  const HydrationApp({
    super.key,
    required this.storage,
    required this.notifications,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider = HydrationProvider(storage, notifications);
        provider.loadData();
        return provider;
      },
      child: MaterialApp(
        title: 'Hydration Coach',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Consumer<HydrationProvider>(
          builder: (context, provider, _) {
            if (provider.profile.onboardingComplete) {
              return const MainShell();
            }
            return const WelcomeScreen();
          },
        ),
      ),
    );
  }
}
