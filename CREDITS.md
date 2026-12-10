# Créditos y licencias

Todo asset de terceros se registra acá **antes** de agregarlo al proyecto.

| Asset | Autor | Fuente (link) | Licencia | Dónde se usa |
|---|---|---|---|---|
| Fuente Monogram (Extended) | Vinícius Menézio (datagoblin) | https://datagoblin.itch.io/monogram | CC0 1.0 (dominio público) | Toda la interfaz (`assets/fonts/`) |

## Motor

- [Godot Engine](https://godotengine.org): licencia MIT. Hay que incluir su aviso de licencia en los créditos del juego.

## Hecho para el juego (sin licencias de terceros)

- **Arte pixel art** (fichas, cartas, íconos, retratos, paneles): generado por código en `src/game/art/`.
- **Efectos de sonido y música**: sintetizados desde cero con `tools/gen_audio.py` (Python + numpy), sin samples externos.
- **Shaders** (fondo, CRT, brillos de fichas): escritos para el proyecto en `assets/shaders/`.
