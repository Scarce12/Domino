# Arquitectura

## Principio central

**La lógica del juego no sabe que existe una pantalla.**

- `src/core/` contiene reglas puras: fichas, pozo, cadena, puntaje y estado de la ronda. Son clases `RefCounted`, sin nodos ni gráficos.
- `src/game/` contiene escenas, animaciones y entrada del jugador. Lee el estado del core y le pide acciones.

Esta separación permite:

1. **Tests automáticos** de las reglas (`tests/`), que corren sin abrir una ventana.
2. **Un simulador de balance** que juega miles de runs en segundos.
3. **Animar el puntaje paso a paso:** el core devuelve un *desglose* (lista de pasos) y la interfaz lo reproduce con juice.

## Estructura de carpetas

```
project.godot
src/
  core/              Reglas puras (sin nodos)
    tile.gd          Ficha: dos mitades, mejora
    pozo.gd          Bolsa de fichas con RNG con semilla
    chain.gd         La cadena en la mesa y sus extremos
    play_result.gd   Resultado de evaluar un turno (+ desglose)
    scoring.gd       Detección de jugadas y cálculo de puntaje
    round_state.gd   Una ronda completa: mano, turnos, descartes
    run_rng.gd       Semillas por flujo (pozo, tienda, etc.)
    amuleto.gd       Clase base de los modificadores
  content/
    amuletos/        Un script por amuleto (heredan de Amuleto)
  game/              Escenas y presentación
    main.tscn
    tile_view.gd     Dibujo procedural de una ficha
assets/              Sprites, fuentes, sonidos (con licencia en CREDITS.md)
tests/               Tests sin interfaz
tools/               Scripts auxiliares (generación de arte, simulador)
docs/                Diseño y planificación
```

## Determinismo

Toda aleatoriedad pasa por `RunRng`, que deriva un `RandomNumberGenerator` independiente por flujo a partir de la semilla de la run (`"pozo"`, `"tienda"`, `"capos"`…). Con la misma semilla, la run se reproduce exactamente. Sirve para reproducir bugs y para los desafíos diarios.

## Contenido como datos

- Cada amuleto es un script pequeño que hereda de `Amuleto` y redefine solo los ganchos que usa (`on_tile_scored`, `on_play_scored`…).
- Los números de balance (objetivos, jugadas, economía) están en constantes centralizadas, no repartidos por el código.

## Cómo correr

```powershell
# Abrir el editor
E:\tools\godot\Godot_v4.7.2-stable_win64.exe --path E:\Game -e

# Correr el juego
E:\tools\godot\Godot_v4.7.2-stable_win64.exe --path E:\Game

# Tests
E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path E:\Game --script res://tests/run_tests.gd

# Simulador de balance (200 runs): también tools\simular.bat
E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path E:\Game --script res://tools/simulate.gd -- 200

# Recorrido automático que guarda capturas de todas las pantallas
E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe --path E:\Game --script res://tools/tour.gd -- E:/Game/build/tour
```

Atajos en `tools/`: `abrir_editor.bat`, `correr_tests.bat`, `simular.bat`.
