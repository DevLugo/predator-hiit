import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/workout_config.dart';
import '../../../services/storage_service.dart';
import '../../workout/providers/workout_provider.dart';
import '../../workout/screens/chase_mode_screen.dart';
import '../../workout/screens/surge_mode_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final StorageService _storage = StorageService();

  UIMode _selectedMode = UIMode.chase;
  double _personalBest = 28.5;
  int _totalWorkouts = 0;
  int _totalRivalsCaught = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    await _storage.initialize();
    final mode = await _storage.getPreferredMode();
    final best = await _storage.getPersonalBestSpeed();
    final workouts = await _storage.getTotalWorkouts();
    final caught = await _storage.getTotalRivalsCaught();

    setState(() {
      _selectedMode = mode;
      _personalBest = best;
      _totalWorkouts = workouts;
      _totalRivalsCaught = caught;
    });
  }

  void _startWorkout() {
    // Initialize workout
    ref.read(workoutProvider.notifier).initialize(
          audioEnabled: true,
          hapticsEnabled: true,
        );

    // Navigate to workout screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _selectedMode == UIMode.chase
            ? const ChaseModeScreen()
            : const SurgeModeScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accentColor =
        _selectedMode == UIMode.chase ? ChaseColors.accent : SurgeColors.accent;
    final backgroundColor = _selectedMode == UIMode.chase
        ? ChaseColors.background
        : SurgeColors.background;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SPRINT',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                          letterSpacing: 6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'HIIT TRAINING',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.4),
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      // TODO: Settings
                    },
                    icon: Icon(
                      Icons.settings_outlined,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 50),

              // Stats cards
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'RECORD',
                      value: '${_personalBest.toStringAsFixed(1)}',
                      unit: 'km/h',
                      accentColor: accentColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'SESIONES',
                      value: '$_totalWorkouts',
                      unit: '',
                      accentColor: accentColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'CAZADOS',
                      value: '$_totalRivalsCaught',
                      unit: '',
                      accentColor: accentColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Mode selector
              Text(
                'MODO DE ENTRENAMIENTO',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 4,
                  color: Colors.white.withOpacity(0.4),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _ModeCard(
                      title: 'CHASE',
                      description: 'Persigue a tus rivales',
                      color: ChaseColors.accent,
                      isSelected: _selectedMode == UIMode.chase,
                      onTap: () {
                        setState(() => _selectedMode = UIMode.chase);
                        _storage.setPreferredMode(UIMode.chase);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ModeCard(
                      title: 'SURGE',
                      description: 'Alcanza cada nivel',
                      color: SurgeColors.accent,
                      isSelected: _selectedMode == UIMode.surge,
                      onTap: () {
                        setState(() => _selectedMode = UIMode.surge);
                        _storage.setPreferredMode(UIMode.surge);
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Rivals preview
              Text(
                '4 OBJETIVOS',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 4,
                  color: Colors.white.withOpacity(0.4),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _RivalPreview(
                    name: 'AMATEUR',
                    speed: '23.4',
                    accentColor: accentColor,
                    opacity: 0.4,
                  ),
                  _RivalPreview(
                    name: 'TU MEJOR',
                    speed: _personalBest.toStringAsFixed(1),
                    accentColor: accentColor,
                    opacity: 0.6,
                  ),
                  _RivalPreview(
                    name: 'PRO',
                    speed: '32.0',
                    accentColor: accentColor,
                    opacity: 0.8,
                  ),
                  _RivalPreview(
                    name: 'MBAPPE',
                    speed: '36.0',
                    accentColor: accentColor,
                    opacity: 1.0,
                  ),
                ],
              ),

              const Spacer(),

              // Start button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _startWorkout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: backgroundColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'COMENZAR',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 4,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Workout info
              Center(
                child: Text(
                  '6 SPRINTS • 30s SPRINT • 45s DESCANSO',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 2,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color accentColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 8,
              letterSpacing: 2,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'DMmono',
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: accentColor,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    unit,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String title;
  final String description;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.description,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white.withOpacity(0.02),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.white.withOpacity(0.06),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isSelected ? color : Colors.white.withOpacity(0.6),
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withOpacity(0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RivalPreview extends StatelessWidget {
  final String name;
  final String speed;
  final Color accentColor;
  final double opacity;

  const _RivalPreview({
    required this.name,
    required this.speed,
    required this.accentColor,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accentColor.withOpacity(opacity * 0.5),
            ),
          ),
          child: Center(
            child: Text(
              name.substring(0, 3),
              style: TextStyle(
                fontSize: 8,
                letterSpacing: 1,
                color: accentColor.withOpacity(opacity),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          speed,
          style: TextStyle(
            fontFamily: 'DMmono',
            fontSize: 11,
            color: Colors.white.withOpacity(0.4),
          ),
        ),
      ],
    );
  }
}
