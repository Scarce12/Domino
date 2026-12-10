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
    estampitas.gd    Consumibles (20): modifican fichas o la ronda
    run_modifier.gd  Efecto oculto de toda la run (lo usan pactos, juegos y apuestas)
    pactos.gd        12 pactos: se ofrecen al vencer a un Capo (ventaja + costo)
    juegos.gd        6 juegos iniciales (con qué fichas y ventajas empieza la run)
    apuestas.gd      8 niveles de dificultad acumulativos
    logros.gd        50 logros (mismos ids que en Steamworks)
    lang.gd          Traducciones: Lang.t("texto en español")
    amuleto.gd       Clase base de los amuletos (ganchos)
    capo.gd          Clase base de los jefes (ganchos)
    run_rng.gd       Semillas por flujo (pozo, tienda, capos, sobres)
  content/
    amuletos/        Un script por amuleto (110)
    capos/           Un script por capo (16)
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
    settings.gd      Autoload: opciones (user://settings.cfg), incluido el idioma
    profile.gd       Autoload: estadísticas, desbloqueos, apuestas y logros (user://profile.json) + puente a Steam
    pad.gd           Autoload: mando / Steam Deck con cursor virtual
    demo.gd          Modo demo (se activa exportando con la característica "demo")
    save_game.gd     Guardado de la run (user://run.json)
    art/             Arte generado por código: paleta, fichas, cartas, íconos, retratos
assets/
  fonts/             Monogram (CC0)
  shaders/           Fondo, CRT, efectos de fichas
  sfx/, music/       Generados por tools/gen_audio.py (4 temas: bar, menú, tienda, capo)
  i18n/textos.csv    Traducciones (inglés y portugués), generado por tools/i18n_build.py
  icon.png/.ico      Ícono del juego (tools/store_art.gd)
store/               Arte para la página de Steam (tools/store_art.gd)
tests/               Tests sin interfaz
tools/               Simulador, recorrido con capturas, hojas de arte, audio, traducciones, arte de Steam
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

## Traducciones

El texto en español es la clave. Los `Label` y `Button` con texto fijo se traducen solos; el texto armado
con `%` pasa por `Lang.t("...") % valores`. Para agregar o cambiar textos:

```powershell
python tools\i18n_build.py --check   # lista lo que falta traducir
python tools\i18n_build.py           # regenera assets/i18n/textos.csv
```

Los nombres propios (amuletos, Capos, estampitas, jugadas, pactos, juegos, apuestas) quedan en español
a propósito: son parte del sabor del juego.

## Exportar

```powershell
# Juego completo y demo (necesita las plantillas de exportación en E:\tools\godot\editor_data\export_templates)
E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path E:\Game --export-release "Windows" E:/Game/build/windows/Dominoom.exe
E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path E:\Game --export-release "Windows Demo" E:/Game/build/windows_demo/Dominoom_Demo.exe

# Arte de Steam e ícono
E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe --path E:\Game --script res://tools/store_art.gd
```

Atajo: `tools\exportar.bat` hace las dos exportaciones.
