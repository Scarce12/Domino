# Documento de Diseño — Dominoom

> Versión 0.1 · Fase 0 (preproducción) · Todo número de este documento es **inicial** y se ajusta con el simulador de balance.

## 1. Pitch en una línea

Un roguelite de construcción de mazo donde armás tu **pozo de fichas de dominó**, las encadenás sobre la mesa para formar **jugadas** y rompés el juego con **amuletos**, estampitas y pactos sospechosos, partida tras partida contra los capos de un bar clandestino.

## 2. Pilares de diseño

1. **Se entiende en 1 minuto.** Cualquiera sabe que en el dominó los números tienen que coincidir. Todo lo demás se aprende jugando.
2. **La mesa importa.** A diferencia de una mano de cartas, la cadena **persiste durante toda la ronda**. Los extremos que dejás abiertos condicionan tus próximos turnos. Planificar es la habilidad central.
3. **Números que explotan.** Fichas × Multiplicador. Las sinergias tienen que sentirse rotas cuando las descubrís.
4. **Riesgo con cara de trato.** Los pactos dan poder enorme a cambio de un costo que también vas a sentir.
5. **Partidas cortas, rejugabilidad larga.** Una run dura entre 25 y 40 minutos, y hay más de 150 piezas de contenido para descubrir.

## 3. Loop principal

```
Run ─┬─ Mesa 1 ─┬─ Rival 1 (Parroquiano) → Tienda
     │          ├─ Rival 2 (Veterano)    → Tienda
     │          └─ Capo (regla especial)  → Tienda + Pacto opcional
     ├─ Mesa 2 ...
     └─ Mesa 8 → Victoria (y luego modo infinito)
```

### 3.1 Una ronda (partida contra un rival)

- Al empezar la ronda, todas las fichas de tu **colección** van al **pozo** y se mezclan.
- Robás hasta tener **7 fichas en mano**.
- Tenés **4 turnos** y **3 descartes**.
- **Turno:** elegís de **1 a 3 fichas** y las colocás en orden sobre los extremos de la cadena (izquierdo o derecho). Cada ficha tiene que coincidir con el extremo donde se apoya.
  - La primera ficha de la ronda abre la mesa y va donde quieras.
- **Descarte:** devolvés hasta 5 fichas al fondo del pozo y robás la misma cantidad. No consume turno.
- Después de cada turno robás hasta volver a 7.
- **Ganás** la ronda si llegás al puntaje objetivo antes de quedarte sin turnos. **Perdés la run** si no llegás.
- Si no tenés ninguna jugada legal, podés **pasar** (gasta un turno) o descartar.

### 3.2 Puntaje de un turno

```
Puntaje = Fichas × Multiplicador
```

Orden de resolución (cada paso se anima en pantalla):

1. **Jugada base:** se detecta la jugada de mayor rango y se toman sus fichas y su multiplicador base, incluido su nivel.
2. **Por cada ficha colocada, en orden:** se suman sus puntos (los de sus dos mitades), luego se aplica su mejora y luego los amuletos que reaccionan a fichas.
3. **Amuletos de jugada**, de izquierda a derecha.
4. Total = `floor(Fichas × Mult)`, que se suma al puntaje de la ronda.

### 3.3 Jugadas

Se cuenta solo la de mayor rango que cumplas.

| Rango | Jugada | Condición | Fichas | Mult |
|---|---|---|---|---|
| 1 | Suelta | 1 ficha | 10 | 1 |
| 2 | Pareja | 2 fichas | 20 | 2 |
| 3 | Doble | Al menos una ficha doble | 30 | 3 |
| 4 | Trío | 3 fichas o más | 35 | 3 |
| 5 | Palo | 3+ fichas y todas comparten un número (con 2 sería casi automático, porque dos fichas encadenadas siempre comparten uno) | 40 | 4 |
| 6 | Escalera | 3+ fichas del mismo lado con valores consecutivos (2→3→4→5) | 50 | 4 |
| 7 | Doble Doble | Al menos 2 fichas dobles | 60 | 5 |
| 8 | Capicúa | Al terminar, los dos extremos de la mesa muestran el mismo número | 80 | 6 |
| 9 | Capicúa Real | Capicúa cerrada con una ficha doble | 100 | 8 |

Cada jugada sube de nivel con **Tizas** (consumible): +fichas y +mult por nivel.

> **Por qué funciona:** la Capicúa casi nunca sale por suerte. Hay que preparar los extremos durante varios turnos, y ese es el núcleo estratégico que nos diferencia.

### 3.4 Economía

- Moneda: **pesos ($)**.
- Al ganar una ronda: $3 (Parroquiano), $4 (Veterano), $5 (Capo), más **$1 por turno sin usar** y **$1 de interés cada $5** ahorrados (máximo $5).
- La tienda ofrece 2 amuletos, 2 consumibles, 1 sobre y la opción de "barajar de nuevo" por $5, que sube $1 cada vez.

## 4. Contenido (estado actual: fase 3)

| Tipo | Qué hace | Cantidad |
|---|---|---|
| **Amuletos** | Modificadores permanentes (5 ranuras). Son el corazón de las sinergias | 110 (31 se desbloquean con logros) |
| **Estampitas** | Consumibles: mejoran, copian, cambian números o destruyen fichas; algunas actúan sobre la ronda (turno, descartes, x2) | 20 |
| **Tizas** | Consumibles que suben el nivel de una jugada | 9 |
| **Mejoras de ficha** | Dorada (+$3), Cristal (x1,5 Mult), Fuego (+4 Mult), Piedra (+30 Fichas) | 4 |
| **Capos** | Jefes con una regla que rompe tu estrategia. Los de regla más dura piden un objetivo 10–15% menor | 16 |
| **Pactos** | Al vencer a un Capo se ofrecen 2: siempre dan algo y siempre cobran algo (dura toda la run) | 12 |
| **Juegos iniciales** | Clásico, del Bar, Dorado, del Santero, Pesado (21 fichas), Doble Nueve (55 fichas) | 6 |
| **Apuestas** | Mesa Blanca a Mesa Dorada: cada nivel suma su regla a las anteriores; se suben ganando con cada juego | 8 |
| **Logros** | Locales y, con GodotSteam, también en Steam | 20 |

### 4.1 Ejemplos de amuletos (para dar el tono)

- **Ficha de la Suerte:** +4 Mult por cada doble jugado.
- **El Contador:** +3 Fichas por cada ficha que ya está en la mesa.
- **Bola de Nieve:** gana x0,2 Mult cada turno que jugás; se derrite si descartás.
- **La Chancha:** gana $2 de valor de venta cada ronda; la rompés cuando necesitás la plata.
- **La Fénix:** si perdés una ronda, la volvés a jugar (y se quema).
- **Reloj de Arena:** las fichas puntúan una vez más por cada turno ya jugado en la ronda.

### 4.2 Pactos (todos)

Sangre (+3 Mult / −1 turno) · Oro (+$12 / objetivos +10%) · Mano (+1 ficha en mano / −1 descarte) ·
Reloj (+1 turno / objetivos +15%) · Codicia (interés +$3 / tienda +$1) · Hueco (+1 lugar de amuleto / −$1 por ronda) ·
Saber (todas las jugadas +1 nivel / objetivos +20%) · Fuego (4 fichas de Fuego / −$6) ·
Riesgo (x1,5 Mult / objetivos +35%) · Pozo (+2 descartes / −1 ficha en mano) · Brazo (+1 ficha por turno / −1 turno) ·
Tijera (se queman tus 4 fichas más bajas / −$3).

### 4.3 Desbloqueos

- Juego del Bar: ganarle a la Mesa 2. Dorado: juntar $25. Santero: usar 10 estampitas. Pesado: ganarle a la Mesa 4. Doble Nueve: ganar una run.
- Apuestas: ganar con un juego en la apuesta N habilita la N+1 para ese juego.

## 5. Progresión y dificultad

- **Objetivos por mesa:** 300 · 800 · 1.800 · 3.500 · 6.500 · 11.000 · 17.000 · 26.000.
  - El Parroquiano pide ×1, el Veterano ×1,5 y el Capo ×1,75 (×1,5–1,6 para los Capos de regla más dura).
  - Con 110 amuletos, 34 Capos y pactos, el bot del simulador (que solo elige la jugada de mayor puntaje inmediato) gana ~11% de las runs en la apuesta 1, con mediana en la mesa 5. Al ganar la run se puede seguir en modo infinito (cada mesa pide x1,9). Una persona que arma sinergias debería ganar bastante más.
- **Curva deseada:** las mesas 1 y 2 se ganan aunque juegues mal. En la 4 necesitás una idea de build. En la 6 necesitás que la build funcione. La 8 exige una sinergia fuerte.
- **Simulador:** un bot juega cientos de runs sin interfaz para medir tasas de victoria por mesa, por Capo y por amuleto (`tools/simulate.gd -- runs semilla juego apuesta`).
- **Metaprogresión:** se desbloquea contenido nuevo, no poder. Un jugador experto puede ganar una run desde la primera partida.

## 6. Dirección de arte (estilo cercano a Balatro, identidad propia)

- **Ambiente:** un bar clandestino de barrio en los 70. Paño verde gastado, puntaje anotado con tiza en una pizarra, humo, luz cálida de neón.
- **Técnica:**
  - **Pixel art** a resolución base 640×360, escalado entero a 1280×720, 1920×1080 y 4K.
  - Fichas dibujadas por código (puntos y bordes) con texturas pixel art encima. Así podemos tener infinitas combinaciones de mejoras sin dibujar cada ficha.
  - **Shaders propios:** fondo animado de humo y remolino, filtro CRT y grano de película, brillo en las fichas especiales, temblor de pantalla en los multiplicadores grandes.
  - **Juice:** las fichas se inclinan al pasar el mouse, los números rebotan, los sonidos suben de tono con cada multiplicador.
- **Paleta:** limitada (~32 colores). Verdes de paño, marfil de ficha, rojo ladrillo, dorado de neón, negro de humo.
- **Tipografía:** fuente pixel libre (candidatas: *Monogram*, *Pixel Operator*, ambas CC0). No usamos la de Balatro.

### 6.1 Pipeline gratuito

| Necesidad | Herramienta / Fuente | Licencia |
|---|---|---|
| Sprites e íconos | Pixelorama / LibreSprite | Gratis |
| Arte generado por código | Scripts de Python que exportan PNG | Propio |
| Base de assets | Kenney.nl, OpenGameArt (filtrado por CC0) | CC0 |
| Efectos de sonido | jsfxr / ChipTone + Audacity | Gratis |
| Música | Itch.io y OpenGameArt (CC0/CC-BY), o encargo más adelante | Variable |
| Fuentes | Monogram / Pixel Operator | CC0 |

> Cada asset de terceros se registra en `CREDITS.md` con su autor, link y licencia. Steam exige que tengamos derechos sobre todo lo que se muestre.

## 7. Plataformas y técnica

- **Motor:** Godot 4.7 (GDScript) con el renderer Compatibility (OpenGL), que corre en PCs viejas y en Steam Deck.
- **Plataformas:** Windows al lanzamiento; Linux y Steam Deck verificado como objetivo.
- **Steam:** logros y guardado en la nube vía GodotSteam (fase 5).
- **Idiomas:** español e inglés al lanzamiento; portugués (Brasil) y chino simplificado como objetivo.
- **Arquitectura:** ver `docs/ARQUITECTURA.md`.

## 8. Nombre: **Dominoom**

Elegido por el usuario. "Capicúa" se descartó porque ya existe un juego con ese nombre en Steam.

- Mezcla "dominó" con "boom" y "doom": combina la explosión de números con el tono de bar peligroso.
- Funciona igual en español y en inglés.
- Pendiente antes de la página de Steam: revisar itch.io, dominios y registros de marca.

## 9. Preguntas abiertas

- ¿Se pueden jugar 3 fichas por turno, o el límite debería ser 2 para que cada turno cuente más? Se decide en el prototipo.
- ¿Los descartes van al fondo del pozo o se pierden por la ronda?
- ¿El spinner (cuatro puntas) es una regla base o solo un amuleto?
