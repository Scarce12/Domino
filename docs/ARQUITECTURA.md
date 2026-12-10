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
    tile.gd          Ficha: dos mitades, mejora (oro, cristal, fuego, piedra)
    pozo.gd          Bolsa de fichas con RNG con semilla
    chain.gd         La cadena en la mesa y sus extremos
    placement.gd     Una ficha + el extremo donde se juega
    moves.gd         Genera todas las jugadas legales (para el bot y las ayudas)
    play_result.gd   Resultado de evaluar un turno (+ desglose paso a paso)
    scoring.gd       Detección de jugadas y cálculo de puntaje
    round_state.gd   Una ronda: mano, turnos, descartes, capo
    run_state.gd     Una run: mesas, rivales, dinero, colección, guardado (to_dict/from_dict)
    shop.gd          Tienda: ofertas, sobres, barajar, vender
    estampitas.gd    Consumibles que modifican fichas para siempre
    amuleto.gd       Clase base de los amuletos (ganchos)
    capo.gd          Clase base de los jefes (ganchos)
    run_rng.gd       Semillas por flujo (pozo, tienda, capos, sobres)
  content/
    amuletos/        Un script por amuleto (30)
    capos/           Un script por capo (9)
    catalog.gd       Índice de todo el contenido
  game/              Presentación
    main.gd/.tscn    Flujo, fondo, CRT, temblor, pausa, opciones, ventanas
    round_screen.gd  Pantalla de ronda y animación del puntaje
    shop_screen.gd   Tienda, sobres y colección
    tile_view.gd     Ficha en pantalla (textura + shader + animaciones)
    card_view.gd     Carta (amuleto, estampita, tiza, sobre) con tooltip
    card_bar.gd      Barra de amuletos y estampitas
    chain_view.gd    La cadena sobre el paño
    ui.gd / fx.gd    Tema, fábricas de controles, partículas y textos flotantes
    sfx.gd           Autoload: efectos con variación de tono y música
    settings.gd      Autoload: opciones (user://settings.cfg)
    save_game.gd     Guardado de la run (user://run.json)
    art/             Arte generado por código: paleta, fichas, cartas, íconos, retratos
assets/
  fonts/             Monogram (CC0)
  shaders/           Fondo, CRT, efectos de fichas
  sfx/, music/       Generados por tools/gen_audio.py
tests/               Tests sin interfaz
tools/               Simulador, recorrido con capturas, hoja de arte, generador de audio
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

# Hoja con todo el arte generado (fichas, cartas, íconos, retratos)
E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe --path E:\Game --script res://tools/art_sheet.gd -- E:/Game/build/arte.png

# Regenerar efectos de sonido y música (Python + numpy)
python E:\Game\tools\gen_audio.py
```

Atajos en `tools/`: `abrir_editor.bat`, `correr_tests.bat`, `simular.bat`.

Nota: los scripts de `tools/` que se corren con `--script` no pueden nombrar las clases de `src/game/` en su tipo
estático (los autoloads `Sfx` y `Settings` todavía no existen cuando se compilan); por eso usan variables sin tipo.
