# Guía completa para publicar Dominoom en Steam

Datos verificados en la documentación oficial de Steamworks el 11/12/2026 (enlaces al final). Los menús de
Steamworks están en inglés y cambian de lugar cada tanto: si algo no está donde dice acá, buscá el nombre.

**Cómo leerla:** lo marcado **(vos)** necesita tu identidad, tu plata o tu contraseña, así que solo lo podés
hacer vos. Todo lo demás ya está hecho en esta carpeta.

---

## 0. ¿Steam o itch.io?

**Steam.** Es donde está la gente que compra este tipo de juego (cartas y roguelites), y tiene lista de deseados,
festivales de demos y guardado en la nube. El juego ya tiene lo que Steam pide: demo, logros y tres idiomas.

| | Steam | itch.io |
|---|---|---|
| Costo de entrada | USD 100 por juego (se recuperan al llegar a USD 1.000 de ingresos) | Gratis |
| Comisión | 30% | La elegís vos (10% por defecto), más el procesador de pagos |
| Quién te encuentra | Steam te muestra según interés y deseados | Casi todo el público lo tenés que llevar vos |
| Tiempo hasta publicar | Semanas (trámites, revisión y esperas obligatorias) | El mismo día |

**itch.io sirve como apoyo, no como reemplazo:** se puede subir ahí la demo gratis para que la prueben amigos y
desconocidos mientras corre el trámite de Steam (sección 11).

---

## 1. El camino completo y las fechas

| Paso | Quién | Cuánto tarda |
|---|---|---|
| 1. Cuenta, contrato, pago y datos fiscales | vos | El trámite de impuestos puede llevar hasta 30 días |
| 2. Crear el juego y cargar la página | vos, copiando lo de `store/` | Una tarde |
| 3. Revisión de la página | Steam | 3 a 5 días hábiles |
| 4. Página "Próximamente" publicada | vos apretás el botón | Mínimo 2 semanas antes de salir (cuanto más, mejor) |
| 5. Subir el juego y pedir revisión | script + vos | 3 a 5 días hábiles |
| 6. Demo | igual que el juego | 3 a 5 días hábiles |
| 7. Lanzar | vos apretás el botón | Mínimo **21 días** después de haber pagado los USD 100 |

### Calendario que recomiendo

El mejor momento para un juego chico es el **Steam Next Fest**, un festival de demos. El de febrero de 2027 está
**cancelado**; el próximo es del **14 al 21 de junio de 2027**.

| Fecha | Qué |
|---|---|
| Diciembre 2026 | Cuenta, pago y trámite de impuestos |
| Enero–febrero 2027 | Página "Próximamente" publicada: empieza a juntar deseados |
| Marzo 2027 | Demo publicada, gente probándola |
| **25 de abril 2027** | Cierra la inscripción al Next Fest (23:59, hora del Pacífico) |
| 10 de mayo 2027 | Fecha para enviar demo y página si querés entrar en la vista previa para la prensa |
| 24 de mayo 2027 | Último día para mandar la demo a revisión |
| **14 al 21 de junio 2027** | Next Fest. El juego **no** puede haber salido antes de que termine |
| 13 de julio 2027 (martes) | Lanzamiento, ya pasada la oferta de verano (24/6 al 8/7) |

Cada juego puede participar en **un solo** Next Fest.

**Si no querés esperar:** haciendo todo seguido se puede lanzar en unas 5 a 7 semanas, pero perdés el festival y
salís con pocos deseados. No lo recomiendo.

---

## 2. Abrir la cuenta de Steamworks (vos)

Tené a mano: documento, datos de tu cuenta bancaria (número, SWIFT, dirección del banco), tu número de
identificación fiscal y una tarjeta.

1. Entrá a <https://partner.steamgames.com/> con tu cuenta de Steam. Activá **Steam Guard en el celular**: más
   adelante es obligatorio para publicar cambios.
2. Elegí registrarte como **individuo** (no hace falta tener empresa).
   Escribí tu **nombre legal exacto**: tiene que coincidir con el titular de la cuenta bancaria.
3. Leé y firmá los dos contratos (confidencialidad y distribución).
4. Pagá los **USD 100**. No se puede con saldo de Steam. Tu banco puede sumar impuestos o recargos.
   **Anotá la fecha**: desde ese día corren los 21 días mínimos hasta poder lanzar.
5. Completá los datos bancarios, la entrevista de impuestos y la verificación de identidad.
   - Si no vivís en Estados Unidos, el formulario es el **W-8BEN**; te pide tu número fiscal local.
   - Estados Unidos retiene entre 0% y 30%, **solo sobre las ventas hechas allá**. Con países con tratado baja
     (España, México y Chile figuran en la lista); Argentina, Uruguay y Colombia no figuran, o sea 30%.
   - Por lo que tengas que declarar en tu país, consultá con un contador.

**Cómo se cobra:** Steam paga una vez por mes, por transferencia en dólares, unos 30 días después de cerrar el mes,
y recién cuando juntaste USD 100.

---

## 3. Crear el juego (vos)

1. En Steamworks, **Create new app** → tipo **Game** → nombre `Dominoom`.
   Antes buscá el nombre en la tienda de Steam. Yo lo busqué en la web el 11/12/2026 y no apareció otro juego
   igual, pero esa búsqueda no reemplaza un registro de marcas.
2. Te dan un **App ID** y un **Depot ID** (suele ser el App ID + 1). Se ven en **App Admin → SteamPipe → Depots**.
3. Abrí [store/steam/ids.txt](../store/steam/ids.txt) y escribilos. No son secretos.
4. Pasámelos también en el chat: con eso cambio el botón "Agregar a deseados" de la demo, que hoy apunta a la
   portada de Steam (`STORE_URL` en `src/game/demo.gd`).

---

## 4. Cargar la página de la tienda (vos, copiando y pegando)

En **App Admin → Edit Store Page**. Todos los textos están en
[store/steam/TEXTOS.md](../store/steam/TEXTOS.md), en español, inglés y portugués.

1. **Basic Info**: nombre, desarrollador, géneros, idiomas y requisitos.
2. **Description**: descripción corta y larga. Arriba hay un selector de idioma: cargá los tres.
3. **Ratings / Content Survey**: las respuestas están en `TEXTOS.md`.
   **Incluye la declaración de inteligencia artificial, que es obligatoria.** Leela y cambiá lo que no te cierre:
   la firmás vos.
4. **Graphical Assets**: subí cada imagen en su lugar.

   | Archivo de `store/` | Tamaño | Dónde va |
   |---|---|---|
   | `header_capsule.png` | 920×430 | Header Capsule |
   | `small_capsule.png` | 462×174 | Small Capsule |
   | `main_capsule.png` | 1232×706 | Main Capsule |
   | `vertical_capsule.png` | 748×896 | Vertical Capsule |
   | `page_background.png` | 1438×810 | Page Background (opcional) |
   | `library_capsule.png` | 600×900 | Library Capsule |
   | `library_header.png` | 920×430 | Library Header |
   | `library_hero.png` | 3840×1240 | Library Hero |
   | `library_logo.png` | 1280×720 | Library Logo (después se acomoda sobre el hero con el mouse) |
   | `community_icon.jpg` | 184×184 | App Icon (Community) |
   | `icon.png` | 256×256 | Shortcut Icon |

   Las cápsulas solo pueden llevar el nombre del juego: ni frases, ni premios, ni "¡Comprá ya!".
5. **Screenshots**: las 7 de `store/capturas/`. Las que terminan en `_es` van en español y las `_en` en inglés.
   Steam pide 5 como mínimo. Orden sugerido: `02_boom`, `03_capo_escribano`, `01_ronda`, `04_tienda`,
   `06_capo_enojado`, `07_pacto`, `05_sobre`.
6. **Trailers**: `store/trailer/trailer_es.mp4` y `trailer_en.mp4`. El tráiler es **obligatorio**. Después de
   subirlo tarda un rato en convertirse.
7. **Release date**: poné la fecha interna real y elegí mostrar solo **"Coming Soon"** o el trimestre.
   Se puede cambiar hasta dos semanas antes.
8. Guardá, revisá la vista previa y apretá **Mark as ready for review**.
9. Cuando te la aprueban, apretá **Publish** para que quede como "Próximamente". Desde ahí ya se puede agregar a
   deseados: es el momento de empezar a compartir el enlace.

---

## 5. Precio (vos)

En **Pricing**. Sugiero **USD 6,99**, y dejar los precios regionales que propone Steam. La revisión del precio tarda
1 a 2 días hábiles. Subir un precio después te deja 30 días sin poder hacer descuentos. Un descuento de
lanzamiento del 10% es lo habitual.

---

## 6. Subir el juego

### Preparación (una sola vez, vos)

1. Bajá el **Steamworks SDK** desde <https://partner.steamgames.com/downloads/list> (pide tu cuenta).
2. Descomprimilo en `E:\tools\steamworks_sdk`, de modo que exista
   `E:\tools\steamworks_sdk\tools\ContentBuilder\builder\steamcmd.exe`.
   Si lo ponés en otro lado, cambiá la línea `SDK=` de `store\steam\ids.txt`.
3. Opcional y recomendado por Steam: crear una segunda cuenta solo para subir builds, con los permisos
   *Edit App Metadata* y *Publish App Changes To Steam*.

### Cada vez que haya una versión nueva

1. Exportar el juego y la demo:

```powershell
E:\Game\tools\exportar.bat
```

2. Subir el juego (cambiá `TU_USUARIO`). La contraseña y el código de Steam Guard te los pide en esa ventana y no
   se guardan en ningún archivo del proyecto:

```powershell
powershell -ExecutionPolicy Bypass -File E:\Game\tools\subir_steam.ps1 -Usuario TU_USUARIO
```

   Para revisar que todo esté bien sin conectarse a Steam, agregá `-SoloArmar` al final.

3. En Steamworks, **SteamPipe → Builds**: en el build nuevo elegí la rama **default** y apretá
   **Set build live**. Sin este paso, el build está subido pero nadie lo recibe.

### Configurar cómo arranca (una sola vez, vos)

1. **Installation → General Installation**: agregá una *Launch Option* con ejecutable `Dominoom.exe`, sistema
   Windows y arquitectura 64-bit.
2. **Publish** (arriba a la derecha) para que Steam tome los cambios. En Steamworks nada vale hasta publicarlo.
3. Probalo: con tu cuenta, instalalo desde tu biblioteca de Steam y jugá una ronda.

---

## 7. Guardado en la nube (vos, 5 minutos, sin código)

**App Admin → Steam Cloud**:

1. Cupo por usuario: `10000000` bytes (10 MB) y `20` archivos. Sobra.
2. En **Auto-Cloud**, dos filas:

   | Root | Subdirectory | Pattern | OS |
   |---|---|---|---|
   | `WinAppDataRoaming` | `Godot/app_userdata/Dominoom` | `run.json` | Windows |
   | `WinAppDataRoaming` | `Godot/app_userdata/Dominoom` | `profile.json` | Windows |

3. **Publish**. No agregues `settings.cfg`: guarda cosas de cada pantalla, como el modo de ventana.

La demo y el juego completo usan la misma carpeta, así que el progreso de la demo pasa solo al juego en la misma PC.

---

## 8. Logros: todavía NO los cargues

Los 50 logros funcionan dentro del juego, pero para que salten **en Steam** falta sumar un complemento gratuito
(**GodotSteam**) y probarlo con tu App ID. Steam revisa que lo que anuncia la página funcione, así que primero va
el complemento y después se cargan. Se puede lanzar sin logros de Steam y agregarlos más tarde.

Cuando esté integrado, el paquete ya está listo en `store/steam/logros/`:

1. **Stats & Achievements → Achievements → Bulk Import/Export**.
2. Primero **exportá** la plantilla vacía y compará los títulos de las columnas con
   `APPID-achievements-definitions.csv` y `APPID-achievements-localization.csv`. Si Steam los cambió, avisame.
3. Reemplazá `APPID` por tu número en los nombres de los archivos, importá las dos planillas y los 100 íconos de
   `iconos/`, y apretá **Save** y después **Publish**.

En la demo conviene dejarlos apagados.

---

## 9. La demo

La demo ya está armada: 2 mesas y una pantalla final que invita a agregar el juego a deseados.

1. **(vos)** En la página principal de tu app: **All associated packages, DLC, demos and tools → Add Demo**.
   Te da otro App ID y otro Depot ID: van en `DEMO_APP_ID` y `DEMO_DEPOT_ID` de `store\steam\ids.txt`.
2. Esperá a que yo cambie el enlace de deseados (paso 3.4) y exportá de nuevo.
3. Subila:

```powershell
powershell -ExecutionPolicy Bypass -File E:\Game\tools\subir_steam.ps1 -Usuario TU_USUARIO -Demo
```

4. **(vos)** *Launch Option* con `Dominoom_Demo.exe`, poner el build en la rama **default** y **Publish**.
5. **(vos)** Mandala a revisión y, cuando la aprueben, publicala. Después volvé a publicar la página del juego
   para que aparezca el botón de la demo.
6. **(vos)** Inscribila en el Next Fest antes del **25 de abril de 2027**.

---

## 10. Revisión final y lanzamiento

**Antes de pedir la revisión del build:**

- [ ] El build está en la rama **default** y se instala y abre desde Steam.
- [ ] Probado en **otra PC** (que no tenga Godot).
- [ ] Se puede salir desde el menú con **Salir**.
- [ ] La página no promete nada que no esté en el juego.
- [ ] 3 a 5 personas jugaron la demo y te contaron qué no entendieron.

**Pasos (vos):**

1. Completá la lista de control de la página principal de la app y pedí la revisión del build, **al menos 7 días
   antes** de la fecha de salida.
2. El día del lanzamiento: **Release App → Publish Now → Release Now**. Nunca sale solo: si no apretás el botón,
   no sale. Evitá los fines de semana.
3. La primera semana, mirá el foro y las reseñas todos los días. Los arreglos se suben igual que en la sección 6;
   con el juego ya publicado, poner un build en vivo pide confirmar con la app del celular.

Para entrar en las ofertas de temporada, el juego tiene que haber salido al menos 30 días antes.

---

## 11. Opcional: la demo en itch.io

Sirve para que la prueben ya, sin pagar nada.

1. **(vos)** Cuenta en <https://itch.io/> → **Upload new project**.
2. Título `Dominoom`, *Kind of project*: **Downloadable**, *Pricing*: **No payments**.
3. Subí `build\windows_demo\Dominoom_Demo.exe` y marcá **Windows**.
4. Portada: `store\main_capsule.png`. Capturas: las de `store\capturas\`. Texto: el de `TEXTOS.md`
   (sin las marcas `[h2]`, `[b]` y `[list]`).
5. Declará el uso de IA: itch.io también lo exige.
6. Al bajarla, Windows puede mostrar un aviso azul de "editor desconocido": es normal en un .exe sin firma digital.
   Desde Steam no suele pasar.

---

## Cómo se regenera cada cosa

| Qué | Comando |
|---|---|
| Juego y demo | `tools\exportar.bat` |
| Imágenes, capturas y tráiler | `powershell -ExecutionPolicy Bypass -File tools\media_tienda.ps1` (o `-Solo arte`, `capturas`, `trailer`) |
| Íconos y planillas de logros | `Godot --headless --path . --script res://tools/logros_steam.gd -- E:/Game/store/steam/logros APP_ID` |

Las capturas y el tráiler no van al repositorio por su tamaño: quedan en `store\capturas` y `store\trailer`.

## Fuentes oficiales

- Alta y trámites: <https://partner.steamgames.com/doc/gettingstarted/onboarding> · costo: <https://partner.steamgames.com/doc/gettingstarted/appfee>
- Lanzamiento: <https://partner.steamgames.com/doc/store/releasing> · revisión: <https://partner.steamgames.com/doc/store/review_process>
- Imágenes: <https://partner.steamgames.com/doc/store/assets/standard> · tráiler: <https://partner.steamgames.com/doc/store/trailer>
- Cuestionario e IA: <https://partner.steamgames.com/doc/gettingstarted/contentsurvey>
- Subida: <https://partner.steamgames.com/doc/sdk/uploading> · demos: <https://partner.steamgames.com/doc/store/application/demos>
- Logros: <https://partner.steamgames.com/doc/features/achievements/ach_guide> · nube: <https://partner.steamgames.com/doc/features/cloud>
- Next Fest y ofertas: <https://partner.steamgames.com/doc/marketing/upcoming_events>
