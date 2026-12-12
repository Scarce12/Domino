# Hoja de ruta

Ritmo estimado: 15–20 h semanales. Cada fase tiene una **puerta**: no se avanza hasta cumplirla.

## Fase 0 — Preproducción (2 semanas) ✔

- [x] Elegir concepto (Dominó roguelite)
- [x] Instalar Godot 4.7.2 en `E:\tools\godot`
- [x] Repo en GitHub y estructura del proyecto
- [x] GDD v0.1
- [x] Núcleo de reglas: ficha, pozo, cadena, jugadas, puntaje, ronda (con tests)
- [ ] Probar las reglas en papel o en el prototipo: ¿la Capicúa se siente bien?
- [ ] Decidir el límite de fichas por turno (2 o 3)
- [x] Nombre: **Dominoom**

**Puerta:** las reglas base se explican en 1 minuto y tienen sentido jugadas a mano.

## Fase 1 — Prototipo feo (3–4 semanas) ✔

- [x] Pantalla de ronda: mano, mesa, seleccionar y colocar fichas, preview de la jugada
- [x] Contador animado de Fichas × Mult (versión básica)
- [x] Rondas encadenadas: 3 rivales por mesa, 8 mesas
- [x] Tienda mínima: 11 amuletos y tizas, vender y barajar
- [x] Pantallas de cobro, victoria y derrota (con semilla repetible)
- [x] Simulador v0 (`tools/simular.bat`): un bot codicioso juega N runs y reporta dónde pierde
- [x] Playtest del usuario: "se entiende, pero todavía no es disfrutable" → la fase 2 ataca eso

**Puerta:** ¿es divertido 10 minutos con cuadrados grises? Si no, se corrige antes de seguir.

## Fase 2 — Vertical slice ✔

- [x] Dirección de arte: paleta de bar de los 70, fuente Monogram, fichas con puntos de colores, cartas e íconos pixel art generados por código
- [x] Fondo animado con shader (paño, lámpara, humo con dither) y filtro CRT opcional
- [x] Juice en el puntaje: sonidos que suben de tono, temblor, chispas, textos flotantes, "¡BOOM!" al superar el objetivo
- [x] Audio: 23 efectos y un loop de jazz de bar, sintetizados (`tools/gen_audio.py`)
- [x] Menú principal, pausa, opciones y guardado de la run
- [x] Cartas rediseñadas (marco, ventana con degradé, placa, gemas de rareza)

## Fase 3 — Producción de contenido ✔ (lo que depende del código)

- [x] 110 amuletos, 32 estampitas, 34 Capos (6 que te tocan las fichas), 12 pactos, 6 juegos iniciales, 8 apuestas, modo infinito
- [x] Perfil con desbloqueos (juegos, apuestas y 31 amuletos por logros), 50 logros y pantalla de Colección
- [x] Música: 4 temas (bar, menú, tienda en bossa, Capo en tango) con fundido entre pantallas
- [x] Rebalanceo con el simulador: el bot gana ~10 %, mediana mesa 6
- [ ] **(vos)** Cuenta de Steamworks (USD 100) y página "Próximamente" — ver `docs/STEAM.md`
- [x] Tráiler y capturas en español e inglés (`tools/media_tienda.ps1`)
- [x] Paquete de subida: textos, imágenes, logros y script de SteamPipe (`store/steam/`, `tools/subir_steam.ps1`)
- [ ] Integrar GodotSteam con el App ID real para que los logros salten en Steam

## Fase 4 — Demo y Next Fest

- [x] Modo demo (2 mesas, pantalla final con "Agregar a deseados"): preset de exportación "Windows Demo"
- [x] Arte de la tienda de Steam e ícono (`store/`, `tools/store_art.gd`)
- [ ] **(vos)** Subir la demo y anotarse en un Steam Next Fest
- [ ] **(vos)** Playtest con 3–5 personas externas, juntar feedback y wishlists

## Fase 5 — Pulido y balance

- [x] Logros locales con puente a Steam (se activa al instalar GodotSteam)
- [x] Traducciones: inglés y portugués (Brasil). Chino: necesita una fuente pixel con CJK (pendiente)
- [x] Mando y Steam Deck: cursor virtual (stick, A, X, Y, B, LB/RB)
- [x] Builds de Windows (juego y demo) con `tools/exportar.bat`
- [x] Consejos para la primera partida (se pueden volver a ver desde Opciones), transición con tramado entre pantallas, logo animado y cartel de récord personal
- [x] Cartas de tienda rediseñadas (amuletos, estampitas, tizas, sobres, pactos) con brillo que sigue al mouse
- [x] Pantalla de inicio nueva (logo de fichas que caen y se voltean en cadena, lámpara, "Capo de la noche")
- [x] Los Capos hablan: ~20 frases cada uno (al azar, al jugar, jugadas grandes, ganar de una, cuando ganás y cuando perdés), con balbuceo de voz según el personaje y arrebatos tachados
- [x] Fichas arrastrables a la mesa (además del clic) y animación de compra en la tienda
- [x] Pantallas anchas (celulares 19.5:9/20:9, ultrawide): la ronda, la tienda y el inicio usan todo el ancho; respeta el notch
- [x] Celular: tocar una carta muestra qué hace; botón "Menú" en la ronda y la tienda
- [x] Idioma "Español (neutro)": tuteo y sin lunfardo (tools/neutro_build.py); el rioplatense sigue de predeterminado
- [ ] Balance fino con datos de playtesters reales
- [ ] **(vos)** Probar en una Steam Deck real

## Fase 6 — Lanzamiento ← ESTAMOS ACÁ (lo que queda depende de vos)

- [ ] **(vos)** Precio (sugerido USD 6,99) y descuento de lanzamiento
- [ ] **(vos)** Fecha, subida del build con SteamPipe y botón de publicar
- [ ] Parches durante las primeras 2 semanas
