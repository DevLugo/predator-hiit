# 🏃 SPRINT HIIT APP - Documento de Desarrollo

## Resumen Ejecutivo

**Nombre del Proyecto:** Sprint HIIT Training App
**Plataforma:** Android (Flutter)
**Concepto:** App de entrenamiento HIIT basada en sprints con comparación en tiempo real contra rivales virtuales (Amateur, Tu Mejor Marca, Profesional, Mbappé)

---

## 1. VISIÓN DEL PRODUCTO

### 1.1 Propuesta de Valor
Una app que convierte entrenamientos de sprint en una experiencia gamificada donde el usuario "persigue" y "alcanza" rivales virtuales en tiempo real, motivado por audio coaching agresivo y feedback háptico.

### 1.2 Usuarios Objetivo
- Futbolistas amateur y semi-profesionales
- Atletas que entrenan velocidad
- Entusiastas del fitness que buscan HIIT outdoor
- Edad: 16-40 años, todos los géneros

### 1.3 Diferenciadores Clave
- Comparación en tiempo real vs benchmarks profesionales reales
- Dos modos de UI (Chase Mode / Surge Mode) seleccionables
- Sistema de audio coaching agresivo y motivacional
- Feedback háptico de proximidad a rivales

---

## 2. ARQUITECTURA TÉCNICA

### 2.1 Stack Tecnológico

```
┌─────────────────────────────────────────────────────────┐
│                    FLUTTER APP                          │
├─────────────────────────────────────────────────────────┤
│  UI Layer          │  State Management  │  Services     │
│  ─────────────     │  ────────────────  │  ──────────   │
│  • Custom Widgets  │  • Riverpod/Bloc   │  • GPS        │
│  • Animations      │  • Local State     │  • Audio      │
│  • Themes          │                    │  • Haptics    │
├─────────────────────────────────────────────────────────┤
│                    DATA LAYER                           │
│  • SharedPreferences (settings, records)                │
│  • SQLite/Hive (workout history)                        │
│  • JSON Assets (rival benchmarks, audio scripts)        │
└─────────────────────────────────────────────────────────┘
```

### 2.2 Dependencias Principales

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  flutter_riverpod: ^2.4.0  # O flutter_bloc
  
  # GPS & Location
  geolocator: ^10.1.0
  
  # Audio
  just_audio: ^0.9.36
  flutter_tts: ^3.8.5
  
  # Haptics
  vibration: ^1.8.4
  
  # Storage
  shared_preferences: ^2.2.2
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  
  # UI
  google_fonts: ^6.1.0
  flutter_animate: ^4.3.0
  
  # Permissions
  permission_handler: ^11.1.0
  
  # Background execution
  flutter_background_service: ^5.0.5
```

### 2.3 Estructura de Carpetas

```
lib/
├── main.dart
├── app.dart
│
├── core/
│   ├── constants/
│   │   ├── colors.dart
│   │   ├── rivals.dart
│   │   └── workout_config.dart
│   ├── theme/
│   │   ├── chase_theme.dart
│   │   └── surge_theme.dart
│   └── utils/
│       ├── speed_calculator.dart
│       └── distance_calculator.dart
│
├── features/
│   ├── onboarding/
│   │   ├── screens/
│   │   └── widgets/
│   │
│   ├── home/
│   │   ├── screens/
│   │   │   └── home_screen.dart
│   │   └── widgets/
│   │
│   ├── workout/
│   │   ├── screens/
│   │   │   ├── workout_screen.dart
│   │   │   ├── chase_mode_screen.dart
│   │   │   └── surge_mode_screen.dart
│   │   ├── widgets/
│   │   │   ├── speed_display.dart
│   │   │   ├── rival_card.dart
│   │   │   ├── progress_bar.dart
│   │   │   └── timer_display.dart
│   │   ├── providers/
│   │   │   └── workout_provider.dart
│   │   └── models/
│   │       ├── workout_state.dart
│   │       └── rival.dart
│   │
│   ├── results/
│   │   ├── screens/
│   │   └── widgets/
│   │
│   └── settings/
│       ├── screens/
│       └── widgets/
│
├── services/
│   ├── gps_service.dart
│   ├── audio_service.dart
│   ├── haptic_service.dart
│   └── storage_service.dart
│
└── shared/
    ├── widgets/
    └── models/
```

---

## 3. MODELOS DE DATOS

### 3.1 Rival Model

```dart
class Rival {
  final String id;
  final String name;
  final String shortName;
  final double speedMs;      // Metros por segundo
  final double speedKmh;     // Kilómetros por hora
  final int priority;        // 1-4 (orden de dificultad)
  
  double currentDistance;    // Distancia actual en carrera
  bool isCaught;             // Si el usuario lo alcanzó
  
  const Rival({
    required this.id,
    required this.name,
    required this.shortName,
    required this.speedMs,
    required this.speedKmh,
    required this.priority,
    this.currentDistance = 0,
    this.isCaught = false,
  });
}

// Rivales predefinidos
const List<Rival> defaultRivals = [
  Rival(
    id: 'amateur',
    name: 'AMATEUR',
    shortName: 'AMA',
    speedMs: 6.5,
    speedKmh: 23.4,
    priority: 1,
  ),
  Rival(
    id: 'personal_best',
    name: 'TU MEJOR',
    shortName: 'TUM',
    speedMs: 7.92,      // Se actualiza con récord del usuario
    speedKmh: 28.5,
    priority: 2,
  ),
  Rival(
    id: 'pro',
    name: 'PRO',
    shortName: 'PRO',
    speedMs: 8.89,
    speedKmh: 32.0,
    priority: 3,
  ),
  Rival(
    id: 'elite',
    name: 'MBAPPÉ',
    shortName: 'MBA',
    speedMs: 10.0,
    speedKmh: 36.0,
    priority: 4,
  ),
];
```

### 3.2 Workout State Model

```dart
enum WorkoutPhase { ready, sprint, rest, complete }

class WorkoutState {
  final WorkoutPhase phase;
  final int currentSprint;
  final int totalSprints;
  final int timeLeft;
  final int elapsedTime;
  final bool isPaused;
  
  // Datos del usuario
  final double currentSpeed;      // km/h
  final double userDistance;      // metros
  final double peakSpeed;         // km/h (máxima del sprint)
  final int heartRate;            // BPM (si disponible)
  
  // Rivales
  final List<Rival> rivals;
  final Rival? nextTarget;
  final int caughtCount;
  
  // Configuración
  final int sprintDuration;       // segundos (default: 30)
  final int restDuration;         // segundos (default: 45)
  final double headStartMeters;   // ventaja inicial rivales
  
  const WorkoutState({
    this.phase = WorkoutPhase.ready,
    this.currentSprint = 1,
    this.totalSprints = 6,
    this.timeLeft = 3,
    this.elapsedTime = 0,
    this.isPaused = false,
    this.currentSpeed = 0,
    this.userDistance = 0,
    this.peakSpeed = 0,
    this.heartRate = 0,
    this.rivals = const [],
    this.nextTarget,
    this.caughtCount = 0,
    this.sprintDuration = 30,
    this.restDuration = 45,
    this.headStartMeters = 3,
  });
}
```

### 3.3 Workout History Model

```dart
class WorkoutSession {
  final String id;
  final DateTime date;
  final int totalSprints;
  final int completedSprints;
  final double peakSpeed;
  final double avgSpeed;
  final int totalRivalsCaught;
  final List<SprintResult> sprints;
  final Duration totalDuration;
  
  const WorkoutSession({...});
}

class SprintResult {
  final int sprintNumber;
  final double peakSpeed;
  final double avgSpeed;
  final double distanceCovered;
  final int rivalsCaught;
  final List<String> caughtRivalIds;
  
  const SprintResult({...});
}
```

---

## 4. SERVICIOS CORE

### 4.1 GPS Service

```dart
abstract class IGpsService {
  Stream<Position> get positionStream;
  Stream<double> get speedStream;  // km/h
  
  Future<void> startTracking();
  Future<void> stopTracking();
  Future<bool> checkPermissions();
  Future<void> requestPermissions();
}

// Configuración GPS
const LocationSettings gpsSettings = LocationSettings(
  accuracy: LocationAccuracy.bestForNavigation,
  distanceFilter: 1,  // Actualizar cada 1 metro
);

// Intervalo de actualización: 500ms para UI fluida
```

### 4.2 Audio Service

```dart
abstract class IAudioService {
  // Control de capas
  Future<void> playAmbient(String assetPath);
  Future<void> playMusic(String assetPath);
  Future<void> stopMusic();
  
  // Coaching de voz
  Future<void> speak(String message, {AudioPriority priority});
  Future<void> speakWithNumber(String template, double number);
  
  // Efectos
  Future<void> playEffect(SoundEffect effect);
  
  // Volumen
  void setMusicVolume(double volume);  // 0.0 - 1.0
  void duckMusic();                     // Bajar para voz
  void restoreMusic();                  // Restaurar después de voz
}

enum SoundEffect {
  countdown,
  sprintStart,
  rivalCaught,
  newRecord,
  sprintEnd,
  allCaught,
  warning,
}

enum AudioPriority { low, medium, high, critical }
```

### 4.3 Haptic Service

```dart
abstract class IHapticService {
  // Patrones predefinidos
  Future<void> lightTap();
  Future<void> mediumTap();
  Future<void> heavyTap();
  
  // Patrones personalizados
  Future<void> rivalCaughtPattern();
  Future<void> newRecordPattern();
  Future<void> countdownPattern();
  Future<void> warningPattern();
  
  // Proximidad (vibración continua basada en distancia)
  Future<void> startProximityFeedback(double distanceMeters);
  Future<void> stopProximityFeedback();
}

// Patrones de proximidad
// 15m+ : Sin vibración
// 10-15m: Pulso cada 2s
// 5-10m: Pulso cada 1s
// 2-5m: Pulso cada 0.5s
// <2m: Vibración continua
```

---

## 5. SISTEMA DE AUDIO COACHING

### 5.1 Categorías de Mensajes

```dart
class CoachingMessages {
  // Countdown
  static const ready = "¡PREPARADO!";
  static const go = "¡AHORA! ¡CORRE!";
  
  // Velocidad
  static String speed(double kmh) => "${kmh.toStringAsFixed(1)} kilómetros hora";
  static String aboveRecord(double diff) => "¡MÁS ${diff.toStringAsFixed(1)} sobre tu récord!";
  static String belowRecord(double diff) => "${diff.toStringAsFixed(1)} por debajo. ¡ACELERA!";
  
  // Rivales
  static String rivalDetected(String name, double dist) => 
    "¡$name a ${dist.toStringAsFixed(0)} metros!";
  static String rivalClose(String name, double dist) => 
    "¡$name a ${dist.toStringAsFixed(0)} metros! ¡ACELERA!";
  static String rivalCaught(String name, int caught, int total) => 
    "¡$name ALCANZADO! $caught de $total";
  static const allCaught = "¡TODOS ALCANZADOS! ¡INCREÍBLE!";
  
  // Tiempo
  static String timeWarning(int seconds) => "¡$seconds SEGUNDOS!";
  static const halfTime = "¡MITAD DEL SPRINT!";
  
  // Motivación
  static const pushHarder = "¡PUEDES MÁS!";
  static const keepGoing = "¡NO PARES!";
  static const almostThere = "¡YA CASI!";
  static const excellent = "¡EXCELENTE!";
}
```

### 5.2 Triggers de Audio

```dart
// Cada 10 segundos: Actualización de velocidad
// Rival a <15m: Notificación de proximidad
// Rival a <5m: Alerta urgente
// Rival alcanzado: Confirmación + siguiente
// 10s restantes: Countdown
// 5s restantes: Countdown intenso
// Nuevo récord: Celebración
```

---

## 6. DISEÑO UI/UX

### 6.1 Temas Disponibles

#### Chase Mode Theme (Oscuro + Dorado)
```dart
class ChaseTheme {
  static const background = Color(0xFF0A0A0A);
  static const surface = Color(0xFF121212);
  static const accent = Color(0xFFD4AF37);       // Dorado
  static const accentLight = Color(0xFFF4E4BC);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0x80FFFFFF);
  static const textMuted = Color(0x40FFFFFF);
  
  static const fontFamily = 'DM Mono';
  static const fontFamilyDisplay = 'Inter';
}
```

#### Surge Mode Theme (Oscuro + Verde)
```dart
class SurgeTheme {
  static const background = Color(0xFF09090B);
  static const surface = Color(0xFF111113);
  static const accent = Color(0xFF10B981);       // Esmeralda
  static const accentLight = Color(0xFF34D399);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0x80FFFFFF);
  static const textMuted = Color(0x40FFFFFF);
  
  static const fontFamily = 'JetBrains Mono';
  static const fontFamilyDisplay = 'Inter';
}
```

### 6.2 Componentes UI Principales

| Componente | Descripción |
|------------|-------------|
| `SpeedDisplay` | Número gigante de velocidad (80-100px) |
| `RivalCard` | Tarjeta de próximo rival con distancia |
| `ProgressSidebar` | Barra lateral con 4 niveles |
| `TimerDisplay` | Countdown con estados |
| `CaughtIndicator` | Dots o badges de rivales alcanzados |
| `RestScreen` | Pantalla de recuperación |
| `ResultsScreen` | Resumen post-sprint |

### 6.3 Animaciones

```dart
// Transiciones
const pageDuration = Duration(milliseconds: 300);
const fadeInDuration = Duration(milliseconds: 600);

// Feedback
const catchPulseDuration = Duration(milliseconds: 400);
const glowDuration = Duration(milliseconds: 2000);

// Countdown
const countdownScale = 1.15;
const countdownDuration = Duration(milliseconds: 1000);
```

---

## 7. FLUJO DE PANTALLAS

```
┌─────────────┐
│  SPLASH     │
└──────┬──────┘
       │
       ▼
┌─────────────┐     ┌─────────────┐
│  ONBOARDING │────▶│  PERMISOS   │
│  (1ª vez)   │     │  GPS/Audio  │
└──────┬──────┘     └──────┬──────┘
       │                   │
       ▼                   ▼
┌─────────────────────────────────┐
│             HOME                │
│  • Selección de modo           │
│  • Configuración workout       │
│  • Historial                   │
└──────────────┬──────────────────┘
               │
               ▼
┌─────────────────────────────────┐
│         PRE-WORKOUT             │
│  • Countdown 3-2-1              │
│  • Muestra rivales              │
└──────────────┬──────────────────┘
               │
               ▼
┌─────────────────────────────────┐
│      WORKOUT (LOOP)             │
│  ┌─────────┐    ┌─────────┐    │
│  │ SPRINT  │───▶│  REST   │    │
│  │ 30s     │    │  45s    │    │
│  └────┬────┘    └────┬────┘    │
│       └──────────────┘         │
│         (x6 sprints)           │
└──────────────┬──────────────────┘
               │
               ▼
┌─────────────────────────────────┐
│          RESULTS                │
│  • Resumen de sesión           │
│  • Rivales alcanzados          │
│  • Nuevo récord (si aplica)    │
│  • Compartir / Repetir         │
└─────────────────────────────────┘
```

---

## 8. TASKS DE DESARROLLO

### FASE 1: Setup del Proyecto (2-3 días)

| ID | Task | Prioridad | Estimación |
|----|------|-----------|------------|
| 1.1 | Crear proyecto Flutter con estructura de carpetas | Alta | 2h |
| 1.2 | Configurar dependencias en pubspec.yaml | Alta | 1h |
| 1.3 | Implementar sistema de temas (Chase/Surge) | Alta | 3h |
| 1.4 | Configurar fuentes (DM Mono, JetBrains Mono, Inter) | Media | 1h |
| 1.5 | Crear constantes (colores, rivales, config) | Alta | 2h |
| 1.6 | Setup de state management (Riverpod/Bloc) | Alta | 3h |

### FASE 2: Servicios Core (4-5 días)

| ID | Task | Prioridad | Estimación |
|----|------|-----------|------------|
| 2.1 | Implementar GPS Service con permisos | Crítica | 6h |
| 2.2 | Implementar cálculo de velocidad desde GPS | Crítica | 4h |
| 2.3 | Implementar Audio Service (TTS + efectos) | Alta | 6h |
| 2.4 | Crear assets de audio (efectos de sonido) | Media | 3h |
| 2.5 | Implementar Haptic Service con patrones | Alta | 3h |
| 2.6 | Implementar Storage Service (SharedPrefs + Hive) | Alta | 4h |
| 2.7 | Testing de servicios en dispositivo real | Crítica | 4h |

### FASE 3: Modelos y Lógica (3-4 días)

| ID | Task | Prioridad | Estimación |
|----|------|-----------|------------|
| 3.1 | Crear modelos de datos (Rival, WorkoutState, etc) | Alta | 3h |
| 3.2 | Implementar WorkoutProvider/Bloc | Crítica | 6h |
| 3.3 | Lógica de carrera: posiciones de rivales | Crítica | 4h |
| 3.4 | Lógica de detección de "catch" (alcanzar rival) | Crítica | 3h |
| 3.5 | Lógica de fases (ready→sprint→rest→complete) | Alta | 4h |
| 3.6 | Sistema de récords personales | Alta | 3h |

### FASE 4: UI - Componentes Base (4-5 días)

| ID | Task | Prioridad | Estimación |
|----|------|-----------|------------|
| 4.1 | SpeedDisplay widget (número gigante) | Alta | 3h |
| 4.2 | RivalCard widget | Alta | 3h |
| 4.3 | ProgressSidebar widget (4 niveles) | Alta | 4h |
| 4.4 | TimerDisplay widget con estados | Alta | 2h |
| 4.5 | CaughtIndicator widget (dots) | Media | 2h |
| 4.6 | Animaciones de catch/glow/pulse | Alta | 4h |
| 4.7 | Countdown screen | Alta | 3h |

### FASE 5: UI - Pantallas Principales (5-6 días)

| ID | Task | Prioridad | Estimación |
|----|------|-----------|------------|
| 5.1 | Home Screen (selección de modo) | Alta | 4h |
| 5.2 | Chase Mode Screen completa | Crítica | 8h |
| 5.3 | Surge Mode Screen completa | Crítica | 6h |
| 5.4 | Rest Screen | Alta | 3h |
| 5.5 | Results Screen | Alta | 4h |
| 5.6 | Settings Screen | Media | 3h |
| 5.7 | Onboarding Screens (3 pantallas) | Media | 4h |

### FASE 6: Integración Audio + Haptics (3-4 días)

| ID | Task | Prioridad | Estimación |
|----|------|-----------|------------|
| 6.1 | Integrar TTS con eventos de workout | Alta | 4h |
| 6.2 | Implementar scripts de coaching por evento | Alta | 4h |
| 6.3 | Integrar haptics con proximidad a rival | Alta | 3h |
| 6.4 | Integrar haptics con eventos (catch, record) | Alta | 2h |
| 6.5 | Audio ducking (bajar música para voz) | Media | 2h |
| 6.6 | Testing de audio en carrera real | Crítica | 4h |

### FASE 7: Persistencia y Historial (2-3 días)

| ID | Task | Prioridad | Estimación |
|----|------|-----------|------------|
| 7.1 | Guardar sesiones de workout | Alta | 3h |
| 7.2 | Pantalla de historial | Media | 4h |
| 7.3 | Actualización de récord personal | Alta | 2h |
| 7.4 | Estadísticas agregadas | Baja | 3h |

### FASE 8: Polish y Testing (3-4 días)

| ID | Task | Prioridad | Estimación |
|----|------|-----------|------------|
| 8.1 | Testing en múltiples dispositivos | Crítica | 6h |
| 8.2 | Optimización de batería (GPS background) | Alta | 4h |
| 8.3 | Optimización de rendimiento UI | Alta | 3h |
| 8.4 | Manejo de errores y edge cases | Alta | 4h |
| 8.5 | Testing de carrera real outdoor | Crítica | 4h |
| 8.6 | Fixes finales y polish | Alta | 4h |

---

## 9. TIMELINE ESTIMADO

```
Semana 1: Fases 1-2 (Setup + Servicios Core)
Semana 2: Fases 3-4 (Modelos + Componentes UI)
Semana 3: Fase 5 (Pantallas Principales)
Semana 4: Fases 6-7 (Audio/Haptics + Persistencia)
Semana 5: Fase 8 (Polish + Testing)

TOTAL: ~5 semanas para MVP funcional
```

---

## 10. CONSIDERACIONES TÉCNICAS

### 10.1 Permisos Android

```xml
<!-- AndroidManifest.xml -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
```

### 10.2 Optimización de Batería

- Usar `LocationAccuracy.high` solo durante sprint activo
- Reducir a `LocationAccuracy.low` durante rest
- Implementar foreground service para GPS continuo
- Permitir al usuario ajustar frecuencia de actualización

### 10.3 Precisión GPS

- Filtrar lecturas con accuracy > 10m
- Suavizar velocidad con moving average (últimas 3 lecturas)
- Detectar "drift" cuando usuario está parado
- Calibración inicial de 5s antes de empezar

### 10.4 Background Execution

- Foreground service con notificación persistente
- Audio continúa en background
- GPS continúa en background
- Haptics funciona con pantalla apagada

---

## 11. ARCHIVOS DE REFERENCIA

### Mockups de Diseño (Incluidos)
- `variant-chase-mode.jsx` - Diseño completo Chase Mode
- `variant-surge-mode.jsx` - Diseño completo Surge Mode
- `audio-system-predator.md` - Sistema de audio coaching

### Assets Necesarios
- Fuentes: DM Mono, JetBrains Mono, Inter (Google Fonts)
- Sonidos: countdown, catch, record, warning, ambient
- Iconos: Personalizados según diseño

---

## 12. CRITERIOS DE ACEPTACIÓN MVP

### Must Have (MVP)
- [ ] GPS tracking funcional con velocidad en tiempo real
- [ ] Un modo de UI funcional (Chase o Surge)
- [ ] 4 rivales con lógica de carrera
- [ ] Timer de sprint/rest funcionando
- [ ] Audio coaching básico (TTS)
- [ ] Feedback háptico en eventos clave
- [ ] Guardar récord personal

### Should Have (v1.1)
- [ ] Segundo modo de UI
- [ ] Historial de workouts
- [ ] Efectos de sonido personalizados
- [ ] Onboarding completo
- [ ] Settings configurables

### Nice to Have (v1.2+)
- [ ] Integración con música del usuario
- [ ] Conexión con smartwatch/HR monitor
- [ ] Modos de entrenamiento adicionales
- [ ] Logros y badges
- [ ] Compartir en redes sociales

---

## 13. CONTACTO Y RECURSOS

### Archivos Entregados
1. Este documento (`sprint-hiit-development-tasks.md`)
2. `variant-chase-mode.jsx` - Mockup interactivo
3. `variant-surge-mode.jsx` - Mockup interactivo
4. `audio-system-predator.md` - Especificación de audio

### Notas para el Desarrollador
- Los archivos .jsx son mockups en React, traducir a Flutter
- Priorizar funcionalidad GPS sobre UI perfecta
- Testear en dispositivo real desde el inicio
- El audio coaching es clave para la experiencia

---

*Documento generado para desarrollo de Sprint HIIT App*
*Versión: 1.0*
*Fecha: Enero 2025*
