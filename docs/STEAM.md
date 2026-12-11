# Steam: página, builds y lanzamiento

Todo lo que se puede dejar listo desde el código ya está hecho. Lo que queda marcado con **(vos)**
necesita tu cuenta, tu plata o tu decisión.

## 1. Lo que tenés que hacer vos

1. **(vos)** Crear la cuenta de Steamworks y pagar el Steam Direct fee (USD 100 por juego, se recupera
   después de USD 1.000 de ventas). Necesita datos fiscales y bancarios.
2. **(vos)** Crear la app (te dan un **App ID**) y, para la demo, una segunda app "Demo" asociada.
3. **(vos)** Cargar la página "Próximamente" con los textos y las imágenes de abajo. Steam revisa la página
   (unos días). Cuanto antes esté publicada, más wishlists se juntan antes del lanzamiento.
4. **(vos)** Cargar los 50 logros en Steamworks con los **mismos ids** de `src/core/logros.gd`
   (por ejemplo `primera_mesa`, `millon`). Ícono: 64×64, uno "logrado" y uno "sin lograr".
5. **(vos)** Elegir precio (sugerido USD 6,99) y fecha. Anotarte en un **Steam Next Fest**
   (febrero, junio u octubre: la inscripción cierra semanas antes) con la demo.
6. **(vos)** Conseguir 3–5 personas que jueguen la demo y te cuenten qué no entendieron.

## 2. Integración con Steam (cuando tengas el App ID)

- Bajar **GodotSteam** como GDExtension para Godot 4.7 (Asset Library o github.com/GodotSteam) y copiarlo en
  `addons/godotsteam/`. No hace falta tocar código: `src/game/profile.gd` ya llama a `Steam.setAchievement`
  y `Steam.storeStats` si el singleton `Steam` existe.
- Agregar al arranque `Steam.steamInitEx(true, APP_ID)` (una línea en `main.gd::_ready`) y, para probar
  sin publicar, un archivo `steam_appid.txt` con el App ID al lado del .exe.
- En `src/game/demo.gd`, cambiar `STORE_URL` por la URL real de la página
  (`https://store.steampowered.com/app/APP_ID/`).
- Guardado en la nube: en Steamworks → Steam Cloud, activar "Auto-Cloud" con la ruta
  `%APPDATA%/Godot/app_userdata/Dominoom/` y los archivos `run.json`, `profile.json`, `settings.cfg`.
  No requiere código.

## 3. Builds

```powershell
tools\exportar.bat
```

Genera `build/windows/Dominoom.exe` (juego completo) y `build/windows_demo/Dominoom_Demo.exe` (demo: 2 mesas
y pantalla final con "Agregar a deseados"). Para subirlos se usa el **SteamPipe ContentBuilder** del SDK de
Steamworks (`steamcmd +login ... +run_app_build ...`): un depot por app.

## 4. Imágenes (en `store/`, regenerables con `tools/store_art.gd`)

| Archivo | Tamaño | Dónde va |
|---|---|---|
| `header_capsule.png` | 920×430 | Cápsula de cabecera |
| `small_capsule.png` | 462×174 | Cápsula chica (listas, búsquedas) |
| `main_capsule.png` | 1232×706 | Cápsula principal (portada de la tienda) |
| `vertical_capsule.png` | 748×896 | Cápsula vertical (rebajas) |
| `library_capsule.png` | 600×900 | Biblioteca: cápsula |
| `library_hero.png` | 3840×1240 | Biblioteca: imagen de fondo (sin logo, Steam lo superpone) |
| `library_logo.png` | 1280×720 | Biblioteca: logo con fondo transparente |
| `page_background.png` | 1438×810 | Fondo de la página |
| `community_icon.png` | 184×184 | Ícono de comunidad |
| `icon.png` / `assets/icon.ico` | 256×256 | Ícono del juego / del .exe |

Faltan **capturas de pantalla** (mínimo 5, 1920×1080): se sacan jugando en pantalla completa con F12 o con
`tools/tour.gd`, eligiendo momentos lindos (un ¡BOOM!, la tienda llena, un Capo, un pacto).
Y un **tráiler** de 30–60 s: lo ideal es grabarlo vos con OBS jugando una run buena.

## 5. Textos de la página

### Nombre
Dominoom

### Descripción corta (ES)
Un roguelite de dominó en un bar lleno de humo. Encadená fichas, armá Capicúas y combiná amuletos para
multiplicar tu puntaje hasta números absurdos antes de que los Capos de la mesa te dejen sin nada.

### Short description (EN)
A domino roguelite set in a smoky bar. Chain tiles, build Capicúas and combine amulets to multiply your
score into absurd numbers before the table's Capos clean you out.

### Descripción larga (ES)

**Dominó, apuestas y humo.**

Cada turno jugás hasta 3 fichas en los extremos de la mesa. Según cómo las juegues armás una jugada
— Pareja, Trío, Escalera, Capicúa, Capicúa Real — y cada jugada suma **Fichas × Mult**.
Llegá al objetivo antes de quedarte sin turnos y pasá al siguiente rival.

- **110 amuletos** que se combinan entre sí: dobles que puntúan dos veces, bolas de nieve de Mult,
  chanchitas de ahorro, una Fénix que te salva una vez.
- **34 Capos**, uno por mesa, cada uno con una regla que rompe tu estrategia (algunos te roban, te traban o te dan vuelta las fichas), y te hablan mientras jugás.
- **Pactos** con un desconocido después de cada Capo: siempre te dan algo, siempre te cobran algo.
- **32 estampitas** para transformar tus fichas para siempre: doradas, de cristal, de fuego, de piedra.
- **6 juegos iniciales**, incluido el Doble Nueve de 55 fichas, y **8 apuestas** de dificultad.
- Pixel art de bar de los 70, jazz y tango sintetizados, y un ¡BOOM! cada vez que rompés el objetivo.
- Partidas de 30–45 minutos. Semillas repetibles. Se juega con mouse o con mando (Steam Deck).

### Long description (EN)

**Dominoes, bets and smoke.**

Each turn you play up to 3 tiles on the ends of the table. How you play them makes a hand — Pareja,
Trío, Escalera, Capicúa, Capicúa Real — and every hand scores **Chips × Mult**.
Hit the target before you run out of turns and move on to the next rival.

- **110 amulets** that feed off each other: doubles that score twice, snowballing Mult,
  piggy banks, a Phoenix that saves you once.
- **34 Capos**, one per table, each with a rule that breaks your strategy (some steal, lock or flip your tiles), and they talk to you while you play.
- **Pacts** with a stranger after every Capo: they always give, they always take.
- **20 holy cards** that change your tiles forever: gold, glass, fire, stone.
- **6 starting sets**, including the 55-tile Double Nine, and **8 difficulty stakes**.
- 70s bar pixel art, synthesized jazz and tango, and a BOOM every time you smash the target.
- 30–45 minute runs. Replayable seeds. Mouse or gamepad (Steam Deck).

### Etiquetas sugeridas
Roguelite, Deckbuilding, Card Game, Strategy, Pixel Graphics, Board Game, Puzzle, Singleplayer,
Casual, Replay Value, Score Attack, Turn-Based Strategy, Indie, 2D, Relaxing.

### Idiomas
Español (interfaz y textos), English, Português - Brasil.

### Requisitos mínimos (Windows)
- SO: Windows 10 64-bit
- Procesador: 2 núcleos, 2 GHz
- Memoria: 2 GB de RAM
- Gráficos: compatible con OpenGL 3.3
- Almacenamiento: 200 MB

### Clasificación de contenido
**(vos)** Lo completás en el cuestionario de Steamworks. Datos útiles: no hay compras dentro del juego ni
azar pagado; "apuestas" es solo el nombre de los niveles de dificultad y la plata del juego es ficticia.
