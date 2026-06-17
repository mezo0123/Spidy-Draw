import 'package:flutter/material.dart';
import 'theme/app_colors.dart';
import 'screens/connection_screen.dart';

void main() {
  runApp(const SpidyDrawApp());
}

class SpidyDrawApp extends StatelessWidget {
  const SpidyDrawApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        return AnimatedTheme(
          data: ThemeData(
            scaffoldBackgroundColor: AppColors.bg,
            textTheme: const TextTheme(bodyMedium: TextStyle(fontFamily: 'Cairo')),
            pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: FadeUpwardsPageTransitionsBuilder()}),
          ),
          duration: const Duration(milliseconds: 600), // Smooth Fade
          child: MaterialApp(
            title: 'Spidy Draw',
            debugShowCheckedModeBanner: false,
            builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
            home: const ConnectionScreen(), 
          ),
        );
      },
    );
  }
}