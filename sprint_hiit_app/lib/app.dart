import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/chase_theme.dart';
import 'features/home/screens/home_screen.dart';

class SprintHIITApp extends ConsumerWidget {
  const SprintHIITApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Sprint HIIT',
      debugShowCheckedModeBanner: false,
      theme: ChaseTheme.theme,
      home: const HomeScreen(),
    );
  }
}
