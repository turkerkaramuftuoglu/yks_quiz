import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yks_quiz/constants/theme.dart';
import 'package:yks_quiz/providers/providers.dart';
import 'package:yks_quiz/services/services.dart';
import 'package:yks_quiz/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Servisleri başlat
  final storageService = StorageService();
  await storageService.init();

  final adService = AdService();
  if (!kIsWeb) {
  await adService.init();
}

  runApp(
    ProviderScope(
      overrides: [
        // StorageService'i gerçek instance ile override et
        storageServiceProvider.overrideWithValue(storageService),
      ],
      child: const YksQuizApp(),
    ),
  );
}

class YksQuizApp extends StatelessWidget {
  const YksQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YKS Quiz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
