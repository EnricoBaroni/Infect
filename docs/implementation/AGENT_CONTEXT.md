# Contexto vigente de Infect

Este documento describe el proyecto actual. La guía de ejecución y las escenas en el repositorio son la fuente de verdad del comportamiento. Los documentos antiguos movidos a [`docs/archive`](../archive/README.md) son referencias históricas, no tareas activas.

## Dirección

Roguelike de acción cenital inspirado en *The Binding of Isaac*, con infección como mecánica propia y una economía de riesgo/recompensa. La demo prioriza una run completa y legible sobre ampliar contenido o construir sistemas genéricos.

## Bucle y valores actuales

- `project.godot` arranca en `ui/main_menu.tscn`; `START RUN` abre `world/world_dungeon_random.tscn`.
- Cada planta genera una sala de preparación/tienda, cuatro salas de combate y una sala de jefe. Al vencerlo aparece la trampilla.
- Hay cuatro configuraciones que se repiten indefinidamente; la profundidad aumenta y la dificultad escala hasta el tier máximo configurado. Todas reutilizan las mismas cinco plantillas de combate. Sus jefes son Rapper, Charger, Summoner y Baby Plum (que conserva el patrón de Artillery).
- Salud inicial/máxima: 3. ADN inicial: 8. Ataque base: 4 proyectiles. Cada proyectil tiene 5 % de probabilidad base de infectar, ajustada por suerte; infectar no quita el daño normal. Los fragmentos heredan el resultado del proyectil que los creó.
- Un enemigo normal genera una recogida de valor 1; uno infectado, de valor 2. Al recoger, se cura un punto si falta salud y el valor restante se convierte en ADN.
- La tienda activa tiene tres puestos independientes a 3/5/8 ADN. Cada uno vende su propia categoría, cambia oferta y sube su propio precio al comprar. Al cambiar de planta se renuevan ofertas y precios, y se conserva el saldo.
- Los 17 objetos disponibles están documentados en [`ITEM_CATALOG.md`](ITEM_CATALOG.md). Las máquinas de gachapón y recursos antiguos se conservan, pero no son la progresión activa.
- El roster normal está limitado explícitamente a Bat, Bully, Globin, Host, Nerd, Pooter y Rapper. Los otros recursos de enemigos se conservan sin incorporarse automáticamente.
- El minimapa está en la esquina superior derecha y muestra el recorrido lineal revelando la sala actual y la siguiente al avanzar; distingue salas visitadas y posición actual. El número de piso solo aparece en el título del menú de pausa. La barra de jefe solo aparece en su sala.
- `Esc` abre/cierra pausa; el menú permite continuar, reiniciar, volver al título y ajustar volumen maestro. Tras morir, Espacio reinicia; también se puede elegir reinicio o menú.

## Arquitectura operativa

- `Player` posee inventario, evaluación de estadísticas, evaluación de ataque, arma y proyectiles. La invulnerabilidad del jugador se controla en `player/player.gd` además del feedback animado.
- `WeaponSystem` construye `AttackData`; `ProjectileSystem` materializa ataques. `Bullet` contiene el proyectil físico y las interacciones con hitbox, infección, impacto y fragmentos.
- `EnemyBase` conserva infección, estados, daño, muerte, efectos y drops. `Room` administra enemigos, puertas, ownership de proyectiles y despeje de encuentros.
- `WorldDungeonRandom` crea salas en cadena y cambia de configuración de planta; `world/world_dungeon.tscn` y la máquina de gachapón son una ruta histórica/manual, no la entrada configurada.
- `StatsUI` se enlaza con el jugador e inventario actuales. `FloorHud` presenta minimapa y barra del jefe; las ofertas de tienda se muestran en un panel compacto inferior derecho. `Pauser` añade el piso al título de pausa; `PauseMenu`, `DeathScreen` y `MainMenu` administran pausa y run.
- El juego apunta a Godot 4.8. Los nodos de sistemas del jugador se crean dinámicamente desde `player.gd`; no convertir esa decisión en refactor salvo que una necesidad concreta lo justifique.

## Validación

El smoke reproducible es `tests/demo_economy_smoke_test.tscn`; se ejecuta con Godot headless y termina explícitamente en `demo_economy_smoke_test: PASS`. Cubre economía, tienda, ataque, infección, objetos, enemigos, progresión, minimapa, barra de jefe, invulnerabilidad y transiciones. La importación headless comprueba recursos/scripts; ninguna de estas comprobaciones sustituye una run visual con teclado.

Estados que deben distinguirse: **implementado**, **estáticamente validado**, **validado con smoke headless**, **validado jugando** y **aplazado**. No llamar gameplay-validated a una prueba headless.

## Prioridad de trabajo

1. Abrir la build en Godot y completar la run de comprobación en [`PLAYTEST_MATRIX.md`](PLAYTEST_MATRIX.md).
2. Corregir bloqueos observados en esa run y registrar evidencia en [`DEMO_PLAN.md`](DEMO_PLAN.md).
3. Ajustar ritmo, daño, economía y legibilidad usando resultados reales.
4. Después decidir si hacen falta más plantillas de habitación y temas distintos para las plantas.

No ampliar pools, roster, bosses, arquitectura procedural ni progresión larga antes de validar el bucle actual. Las ideas de largo plazo se apuntan en [`backlog.md`](backlog.md), sin tratarlas como compromisos de demo.

## Límites y deuda conocida

- Cuatro pisos de configuraciones no equivalen a cuatro biomas: los layouts se repiten. La variedad visual/contenido futuro depende de diseño del usuario.
- La lista de objetos es corta (17), deliberada y activa; las referencias a 295 objetos y gacha de la documentación antigua no describen este checkout.
- Los sprites de ataque/jefes y algunas interfaces se han integrado, pero necesitan revisión visual y de escala en una ventana.
- Hay sistemas de estados y efectos de objetos que exceden el pool actual. Mantenerlos fuera del flujo activo hasta que un objeto de demo los necesite.
- `InfectionState` sigue representando principalmente el booleano infectado; ampliarlo solo si el diseño requiere más estados o duración.
- Las salas son actualmente una cadena lineal, no un grafo explorable. El minimapa refleja ese contrato; no inventar bifurcaciones.

## Documentos vigentes

- [`DEMO_PLAN.md`](DEMO_PLAN.md): hitos y comprobaciones del código actual.
- [`PLAYTEST_MATRIX.md`](PLAYTEST_MATRIX.md): prueba manual corta para la build actual.
- [`backlog.md`](backlog.md): prioridades, mejoras posteriores y deuda de documentación.
- [`ITEM_CATALOG.md`](ITEM_CATALOG.md): catálogo activo y rutas de iconos.
- [`docs/archive`](../archive/README.md): contexto, backlog y matriz antiguos conservados para consulta.
