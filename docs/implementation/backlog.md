# Backlog vigente

Este backlog sustituye la cola histórica de slices de agosto de 2026. La secuencia extensa anterior se conserva en [`docs/archive/BACKLOG_LEGACY_2026-08.md`](../archive/BACKLOG_LEGACY_2026-08.md); sus ideas no son compromisos actuales.

## Prioridad 0 — Cierre de la demo con prueba manual

Completar una run en Godot siguiendo [`PLAYTEST_MATRIX.md`](PLAYTEST_MATRIX.md). Registrar problemas reales antes de tunear sistemas. Debe cubrir controles, daño/invulnerabilidad, despeje de salas y enemigo que aparece al morir Globin, economía, tiendas, mutaciones, los cuatro bosses, trampilla/endless, pausa, reinicio y menú.

## Prioridad 1 — Correcciones respaldadas por la prueba

- Confirmar que la invulnerabilidad de 0,8 s se ve y evita golpes ya encolados; revisar en particular el contacto durante la carga del Charger.
- Revisar legibilidad y escala de minimapa, barra del jefe, piso actual, iconos de objetos, deltas de stats y sprites de ataques en la resolución escalada del juego.
- Evaluar un generador de salas en grafo para reemplazar la ruta lineal. La sala base ya expone cuatro puertas físicas, pero el generador conecta solo los roles de avance/retroceso y el minimapa usa índices lineales. Reutilizar plantillas requiere definir conexiones cardinales, número/forma de bifurcaciones, regla de visita y revelado del mapa, y ubicar el jefe en un nodo terminal; no está implementado.
- Probar en ventana pausa/reanudación, ajuste de volumen, volver al título y reinicio con Espacio tras morir.
- Ajustar dificultad, duración de salas, daño de jefes o economía solo si la run revela problemas medibles.

## Prioridad 2 — Contenido que requiere decisión/diseño

- Si se quiere que cada planta tenga identidad propia, definir cuántos layouts, fondos, obstáculos y encuentros exclusivos se necesitan antes de crear plantillas. Actualmente los cuatro slots de jefe comparten cinco layouts y se repiten en endless.
- Acordar qué objetos son esenciales para una demo corta y revisar sus sinergias en juego antes de ampliar el pool activo.
- Seleccionar arte final para objetos/ataques donde el icono o el efecto actual sea provisional.

## Después de la demo

Ideas conservadas, no planificadas:

- Grafo de habitaciones, bifurcaciones, persistencia de salas despejadas, generación determinista y herramientas de depuración.
- Biomas y progresión escolar (primaria, instituto, universidad), materias, layouts por tema y variantes de enemigos.
- Habitaciones secretas/recompensa/enfermería, NPCs/amistad y progresión académica.
- Ampliación Isaac-like de pools, objetos activos, trinkets, familiars y transformaciones, si el juego los necesita.

No empezar estos sistemas antes de terminar el test manual del bucle de combate/infección/tienda.

## Deuda y conservación de referencias

- Hay código de la ruta manual `WorldDungeon`, gachapones y máquinas de desarrollo que no usa la entrada normal. Sus escenas pueden ser útiles para comparar/prototipar y todavía tienen referencias entre escenas; se conservan en su ubicación y se identifican como legacy, sin incluirlas en el loop activo.
- Hay clases de efectos y estados cuyo contenido no aparece en los 17 objetos activos. No borrarlas ni cargarlas desde una pool por escaneo; reutilizarlas solo cuando una decisión de diseño las vuelva a necesitar.
- El contexto anterior tenía referencias a documentos de arquitectura/diseño ausentes en este checkout y estados que contradicen el código. Esa documentación se preserva en `docs/archive` para consulta, pero no se usa como especificación vigente.
- Evitar optimizaciones preventivas: la cadena actual tiene seis salas por planta y ownership local de proyectiles. Perfilar antes de añadir registros globales o caches.
