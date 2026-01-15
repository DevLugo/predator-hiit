# 🎧 SISTEMA DE AUDIO COACHING - PREDATOR MODE

## Filosofía de Diseño

**Principio central:** El usuario está CORRIENDO. No puede mirar la pantalla constantemente.

```
CANALES DE INFORMACIÓN:
├── 🎧 AUDIO (80% de la comunicación) ← PRINCIPAL
├── 📳 HAPTICS (15% - feedback inmediato)
└── 👁️ VISUAL (5% - glances rápidos de 1-2 seg)
```

---

## 1. Arquitectura del Sistema de Audio

### 🔊 Capas de Sonido (Simultáneas)

| Capa | Contenido | Volumen Base |
|------|-----------|--------------|
| **Ambiente** | Latido de corazón sincronizado con HR | 20% |
| **Música** | Playlist del usuario o beats energéticos | 60% |
| **Coaching** | Mensajes de voz del coach | 100% (duckea música) |
| **Efectos** | Alertas, kills, warnings | 100% |

### 🎚️ Audio Ducking
Cuando hay mensaje de voz:
- Música baja a 20%
- Ambiente baja a 10%
- Mensaje de voz al 100%
- Fade back en 0.5s después del mensaje

---

## 2. Voz del Coach - Personalidad "PREDATOR"

### 🎭 Características de la Voz

| Atributo | Especificación |
|----------|----------------|
| **Género** | Masculino grave / Femenino potente (seleccionable) |
| **Tono** | Agresivo, directo, sin filtros |
| **Velocidad** | Rápida (1.2x normal) |
| **Efectos** | Leve reverb "estadio", compresión fuerte |

### 🗣️ Ejemplos de Estilo

```
❌ Estilo genérico: "Buen trabajo, sigue así"
✅ Estilo Predator: "¡ESO ES! ¡HUELEN TU MIEDO! ¡ACÁBALOS!"

❌ Estilo genérico: "Tu velocidad ha bajado un poco"
✅ Estilo Predator: "¡¿QUÉ HACES?! ¡SE ESCAPAN! ¡MUÉVETE!"

❌ Estilo genérico: "Has alcanzado a un competidor"
✅ Estilo Predator: "💀 ELIMINADO. Uno menos. ¡SIGUE CAZANDO!"
```

---

## 3. Eventos de Audio y Triggers

### 🏃 Durante el Sprint

#### A) Actualizaciones Periódicas (cada 10 segundos)

| Condición | Mensaje de Voz | Efecto Sonido |
|-----------|----------------|---------------|
| Velocidad > Personal Best | "¡RÉCORD! ¡{speed} kilómetros hora! ¡MANTÉN!" | Rugido épico |
| Velocidad = Best ±1 | "Igualando tu mejor marca. ¡UN POCO MÁS!" | Heartbeat intenso |
| Velocidad < Best -2 | "¡{gap} por debajo de tu récord! ¡DESPIERTA!" | Alarma grave |
| Velocidad < Best -5 | "¡PATÉTICO! ¡Tu mejor versión te está HUMILLANDO!" | Sirena de alerta |

#### B) Eventos de Caza (Distancia a Presa)

| Distancia a Presa | Mensaje de Voz | Efecto |
|-------------------|----------------|--------|
| < 15m | "¡PRESA DETECTADA! ¡{name} a {distance} metros!" | Ping de radar |
| < 8m | "¡LO TIENES! ¡{distance} metros! ¡ACELERA!" | Heartbeat rápido |
| < 3m | "¡¡AHORA!! ¡¡CÁZALO!!" | Música intensifica |
| = 0 (Kill) | "💀 ¡{name} ELIMINADO! ¡{kills} de {total}!" | Sonido de kill + vibración |

#### C) Eventos de Tiempo

| Momento | Mensaje de Voz | Efecto |
|---------|----------------|--------|
| Sprint inicio | "¡CAZA INICIADA! ¡{targets} presas te esperan!" | Rugido + drop musical |
| 50% tiempo | "¡MITAD DEL CAMINO! ¡{kills} eliminados!" | Beat intensifica |
| 10 seg restantes | "¡DIEZ SEGUNDOS! ¡VACÍA EL TANQUE!" | Countdown beeps |
| 5 seg restantes | "¡CINCO! ¡CUATRO! ¡TRES!..." | Countdown + crescendo |
| Sprint fin | Resumen según kills | Según rendimiento |

#### D) Eventos de Ritmo Cardíaco

| HR % del Máximo | Mensaje de Voz |
|-----------------|----------------|
| < 70% | "Tu corazón está dormido. ¡NO ESTÁS DANDO NADA!" |
| 70-80% | "Calentando... pero esto no es suficiente." |
| 80-90% | "¡Buen ritmo! ¡Ahora llévalo al LÍMITE!" |
| > 90% | "¡ZONA ROJA! ¡ESTO es dar todo! ¡NO PARES!" |
| > 95% | "¡¡BEAST MODE ACTIVADO!! ¡¡IMPARABLE!!" |

---

## 4. Sistema de Haptics (Vibraciones)

### 📳 Patrones de Vibración

| Evento | Patrón | Duración |
|--------|--------|----------|
| **Presa cerca (<10m)** | Pulsos rápidos | Continuo mientras cerca |
| **Kill confirmado** | Vibración larga + 2 cortas | 800ms |
| **Nuevo récord** | 3 vibraciones medias | 600ms |
| **Alerta velocidad baja** | 2 vibraciones largas | 500ms |
| **Countdown 3-2-1** | 1 pulso por segundo | 3s |
| **Sprint terminado** | Patrón de éxito/fracaso | 1s |

### 🎯 Haptics de Proximidad (Innovador)

Cuando te acercas a una presa, la vibración aumenta:
```
15m → Pulso cada 2 segundos
10m → Pulso cada 1 segundo  
5m  → Pulso cada 0.5 segundos
3m  → Vibración continua
0m  → KILL CONFIRMATION (patrón especial)
```

**Esto permite saber qué tan cerca estás SIN mirar la pantalla.**

---

## 5. Script Completo de una Sesión

### 🎬 Ejemplo: Sprint de 30 segundos

```
[0:00] 🔊 "¡CAZA INICIADA! 4 presas. Primero: AMATEUR a 15 metros."
       📳 Vibración de inicio
       🎵 Beat drop, música sube

[0:05] 🔊 "28 kilómetros hora. Tu récord es 28.5. ¡SUPÉRALO!"
       📳 -

[0:08] 🔊 "¡AMATEUR a 8 metros! ¡ACELERA!"
       📳 Pulsos rápidos comienzan

[0:11] 🔊 "¡3 METROS! ¡¡AHORA!!"
       📳 Vibración intensa

[0:12] 🔊 "💀 ¡AMATEUR ELIMINADO! 1 de 4. Siguiente: TU MEJOR YO."
       📳 Kill confirmation
       🎵 Efecto de éxito

[0:15] 🔊 "¡MITAD DEL SPRINT! 29 kilómetros hora. ¡ESTÁS EN FUEGO!"
       📳 -

[0:18] 🔊 "TU MEJOR YO a 10 metros. ¿Vas a dejar que te gane?"
       📳 Pulsos comienzan

[0:22] 🔊 "¡5 metros de tu mejor versión! ¡NO TE RINDAS!"
       📳 Pulsos rápidos

[0:25] 🔊 "¡DIEZ SEGUNDOS! ¡CÁZATE A TI MISMO!"
       📳 Countdown vibration
       🎵 Música intensifica

[0:27] 🔊 "¡3 metros! ¡AHORA O NUNCA!"
       📳 Vibración continua

[0:28] 🔊 "¡¡LO TIENES!! ¡¡EMPUJA!!"

[0:29] 🔊 "💀 ¡TU MEJOR YO ELIMINADO! ¡¡NUEVO RÉCORD!!"
       📳 Doble kill + éxito
       🎵 Efecto épico

[0:30] 🔊 "¡CAZA TERMINADA! 2 presas eliminadas. Incluyendo TU RÉCORD. 
        ¡DEPREDADOR!"
       📳 Patrón de victoria
       🎵 Música baja, ambiente de recuperación
```

---

## 6. Tecnología de Implementación

### 🛠️ Text-to-Speech Recomendado

| Opción | Calidad | Latencia | Costo |
|--------|---------|----------|-------|
| **ElevenLabs** | ⭐⭐⭐⭐⭐ | 200ms | $$ |
| **Amazon Polly** | ⭐⭐⭐⭐ | 100ms | $ |
| **Google WaveNet** | ⭐⭐⭐⭐ | 150ms | $ |
| **Pre-grabado** | ⭐⭐⭐⭐⭐ | 0ms | $$$ inicial |

### 🎯 Recomendación: Híbrido

```
MENSAJES FIJOS (Pre-grabados):
- Countdowns
- Kills confirmados
- Frases motivacionales comunes
- Efectos de sonido

MENSAJES DINÁMICOS (TTS):
- Números específicos (velocidad, distancia)
- Nombres de presas
- Estadísticas personalizadas
```

### 📱 APIs Necesarias

```javascript
// Estructura básica del Audio Manager

class PredatorAudioManager {
  // Capas de audio
  ambientLayer: AudioPlayer     // Heartbeat
  musicLayer: AudioPlayer       // Playlist usuario
  coachLayer: AudioPlayer       // Voz TTS
  effectsLayer: AudioPlayer     // SFX
  
  // Estado
  currentHR: number
  currentSpeed: number
  nearestPrey: Prey
  
  // Métodos principales
  speak(message: string, priority: 'low'|'medium'|'high')
  playEffect(effect: 'kill'|'alert'|'countdown'|'record')
  triggerHaptic(pattern: HapticPattern)
  updateProximityFeedback(distance: number)
}
```

---

## 7. Configuración de Usuario

### ⚙️ Opciones de Audio

| Setting | Opciones | Default |
|---------|----------|---------|
| **Voz del coach** | Masculino Agresivo / Femenino Potente / Neutro | Masculino |
| **Frecuencia de mensajes** | Alta / Media / Baja | Alta |
| **Idioma** | ES / EN / PT | ES |
| **Música** | Spotify / Apple Music / Sin música | Spotify |
| **Volumen voz** | 0-100% | 100% |
| **Haptics** | On / Off | On |
| **Modo nocturno** | Menos agresivo | Off |

### 🎚️ Presets

| Preset | Descripción |
|--------|-------------|
| **BEAST** | Máxima agresividad, todos los mensajes, haptics intensos |
| **FOCUS** | Solo información crítica, menos interrupciones |
| **SILENT** | Solo haptics y efectos, sin voz |

---

## 8. Métricas de Audio

### 📊 Analytics a Trackear

- Mensajes que más correlacionan con aumento de velocidad
- Momento óptimo para dar feedback (cada X segundos)
- Efectividad de haptics vs audio
- Preferencias de voz por demografía

---

## Resumen: Distribución de Información

```
┌─────────────────────────────────────────────────────────────┐
│                    MIENTRAS CORRES                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  👁️ VISUAL (glances de 1-2 seg):                           │
│     • Número de velocidad GIGANTE                           │
│     • Color del fondo (verde/rojo)                          │
│     • Contador de kills                                     │
│                                                             │
│  🎧 AUDIO (información continua):                           │
│     • Velocidad actual cada 10s                             │
│     • Distancia a presa                                     │
│     • Comparación con récord                                │
│     • Motivación/Presión                                    │
│     • Countdown                                             │
│                                                             │
│  📳 HAPTICS (feedback inmediato):                           │
│     • Proximidad a presa (pulsos)                           │
│     • Kill confirmado                                       │
│     • Alertas de velocidad                                  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

*Documento: Sistema de Audio Coaching - Predator Mode*
*Versión: 1.0*
