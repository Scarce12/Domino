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

## Fase 2 — Vertical slice (6–8 semanas) ← ESTAMOS ACÁ

- [x] Dirección de arte: paleta de bar de los 70, fuente Monogram, fichas con puntos de colores, cartas e íconos pixel art generados por código
- [x] Fondo animado con shader (paño, lámpara, humo con dither) y filtro CRT opcional
- [x] Juice en el puntaje: sonidos que suben de tono, temblor, chispas, textos flotantes, "¡BOOM!" al superar el objetivo
- [x] Audio: 23 efectos y un loop de jazz de bar, sintetizados (`tools/gen_audio.py`)
- [x] Contenido: 30 amuletos en 4 rarezas, 9 estampitas, 9 tizas, 3 sobres, 4 mejoras de ficha
- [x] 9 capos con reglas (uno por mesa, sorteado)
- [x] Menú principal, pausa, opciones (volúmenes, CRT, temblor, velocidad, pantalla completa) y guardado de la run
- [x] Simulador actualizado (usa estampitas, sobres y tizas) y rebalanceo: el bot gana ~11 %, mediana mesa 5
- [ ] Playtest del usuario con la versión nueva
- [ ] Playtest con 3–5 personas externas
- [ ] Revisión del arte con ojo humano (posible ayuda de una artista)

**Puerta:** alguien externo juega 3 runs seguidas porque quiere.

## Fase 3 — Producción de contenido (12–16 semanas)

- [ ] 70+ amuletos, 20 estampitas, 15+ capos, 12+ pactos, 6 juegos iniciales
- [ ] Metaprogresión (desbloqueos) y apuestas 1–8
- [ ] Música y sonido final
- [ ] Cuenta de Steamworks (USD 100) y **página de Steam "Próximamente"**
- [ ] Tráiler v1

## Fase 4 — Demo y Next Fest (4–6 semanas)

- [ ] Demo pública (2 mesas, contenido limitado)
- [ ] Steam Next Fest (febrero, junio u octubre)
- [ ] Recolección de feedback y wishlists

## Fase 5 — Pulido y balance (6–8 semanas)

- [ ] Balance con el simulador y con playtesters
- [ ] Logros y guardado en la nube (GodotSteam)
- [ ] Traducciones: inglés, portugués (Brasil), chino simplificado
- [ ] Steam Deck: controles y lectura de texto
- [ ] Rendimiento y bugs

## Fase 6 — Lanzamiento

- [ ] Lanzamiento con precio de USD 5–8 y descuento de lanzamiento
- [ ] Parches durante las primeras 2 semanas
