# Infect demo implementation plan

> **Prioridad documental:** la sección final “Estado actual y nuevo HUD/pausa” es la actualización más reciente y prevalece sobre cualquier nota anterior que diga que los pisos 3–4 están bloqueados, que el cuarto jefe es Artillery sin apariencia Baby Plum, que no hay iconos o que el flujo arranca directamente en la sala. El historial de hitos se conserva debajo.

## Current milestone: combat, DNA economy, shop, and basic pools

**Status: implemented and headless smoke-tested; visual gameplay validation remains pending.**

### Combat and economy

- Player starts at **3/3 health** and **8 DNA**. Run reset restores those values. Advancing a floor preserves unspent DNA.
- Base tear attack fires **4 projectiles** per firing action.
- Infection chance is **5% per projectile**. Existing luck evaluation scales it from 5% at 0 luck to a 50% cap at 10 luck. Proc projectiles are green, retain their normal damage, and infect on hit. Explosion hits from such a projectile also retain their normal damage.
- Each enemy spawns one physical drop: value **1** normal, **2** infected. A pickup heals one point if health is missing; remaining value is added to DNA. A collected flag prevents duplicate payout from repeated overlap callbacks.

### Shop and active pools

The active Gacha Room now has three independent stands. Offers display name, description, and price. Purchases require sufficient DNA, re-stock immediately, and increase only that stand's base price by one. On floor transition, offers are rerolled and prices reset to **3 / 5 / 8 DNA**, while DNA is preserved. Steam Sale applies the existing global price multiplier. Lab Coupon discounts one selected offer by **1 DNA per coupon per floor**.

Pools are allowlists in `world/shop_stand.gd`; item directory scanning is not used:

- **Adaptations:** Blood Clot, Roid Rage, Screw, Cat-O-Nine-Tails, Growth Hormones.
- **Economy / Infection:** Green Bounty, Patient Zero, Contagious Shot, Steam Sale, Lab Coupon.
- **Attack Mutations:** Cricket's Body (`crickets_body` resource), Spoon Bender, Rubber Cement, 20/20.

Gachapon scenes and resources remain in the repository for historical reference but are no longer placed in the active shop room. New effects use the existing inventory, reactive-effect and attack-evaluation pipelines. Contagious Shot grants one extra hit only to infection-proc projectiles. Patient Zero has a luck-adjusted chance to infect the nearest living, uninfected enemy within 120 pixels when an infected enemy dies. 20/20 adds four shots to the base four-shot volley and retains its 20% damage reduction.

### Files changed in this milestone

- Shop state and run reset: `system/Global.gd`, `world/world_dungeon.gd`, `world/world_dungeon_random.gd`, `items/effects/shop_price_multiplier_runtime.gd`.
- Combat, drops and active room: `attacks/attack_data.gd`, `attacks/bullet.gd`, `player/systems/weapon_system.gd`, `world/drop.gd`, `world/templates/gacha_room_template.tscn`, `world/shop_stand.gd`, `world/shop_stand.tscn`.
- Items/effects: `items/effects/contagious_shot_effect.gd`, `items/effects/patient_zero_effect.gd`, `items/effects/patient_zero_runtime.gd`, `items/effects/lab_coupon_effect.gd`, `items/effects/lab_coupon_runtime.gd`, `items/data/contagious_shot.tres`, `items/data/patient_zero.tres`, `items/data/lab_coupon.tres`, `items/data/twenty_twenty.tres`.
- Starting health: `player/player_base_stats.tres`, `player/player_stats.tres` (carried forward from the prior combat foundation).
- Reproducible checks: `tests/demo_economy_smoke_test.gd`, `tests/demo_economy_smoke_test.tscn`.
- Guidance: `AGENTS.md`.

### Checks run

- Godot 4.7.2 headless editor scan/import completed without GDScript parse errors after fixing one static type annotation. The installed Steam build reports it cannot write `user://logs` / editor settings and cannot read the Windows root certificate store; these environment warnings did not prevent running the project checks.
- `godot --headless --path . --quit-after 180 res://tests/demo_economy_smoke_test.tscn` — **PASS**. Checks starting health/DNA, base infection chance and luck scaling, infected projectile damage + infection + green tint, 20/20 volley scaling, normal/infected pickup healing and DNA conversion, one-time pickup, explicit pool sizes, purchase balance guard, independent prices, floor reset with DNA preservation, Lab Coupon, and run reset against stale shop effects.
- `godot --headless --path . --quit-after 180` — project main scene started without gameplay script errors in the captured output.
- `git diff --check` — **PASS** (only line-ending normalization warnings).

### Remaining validation and scope

Visual presentation and live player input have not been verified in the Godot window. The patient-zero propagation and second-target infection behavior are statically implemented but are not exercised probabilistically by the smoke test. Other new attack mutations remain for the next milestone. This milestone is complete; stop here.

## Current milestone: Soy Milk, Proptosis, and Lord of the Pit

**Status: implemented and headless smoke-tested; visual gameplay validation remains pending.**

### Implemented behavior

- Soy Milk is in the attack mutation pool. It multiplies damage and the fire interval by **0.2** (about five times the firing rate). Its stat effect runs after additive stat effects, so it remains 20% of the corresponding post-additive damage with 20/20 and other stat upgrades. Stats still reset from the base resource on every recalculation, so the multiplier does not compound.
- Proptosis is in the attack mutation pool. Configurable defaults are size **2.0 → 0.55**, damage multiplier **2.5 → 0.35**, over **120 traveled pixels**. Both visual sprite and hitbox scale with distance. Fragments begin at their parent’s distance progress and use the parent’s pre-Proptosis damage as their base, then decay along the same curve. Cricket’s Body remains limited to one fragment generation.
- Lord of the Pit is in the attack mutation pool. Bush and Grass use collision layer 7; while active, the player ignores layer 7 and enables enemy layer 3 so enemies remain blockers. Wall layer 1 and all other original mask bits remain active. A blue drawn aura and tinted, widened existing shadow provide feedback. Duplicate sources are reference-counted and restore the original mask/shadow when the final source is removed.
- Projectile infection is rolled once. Cricket’s Body fragments and spawned shards copy the resolved infected/not-infected result and mark it resolved, so setup does not roll again. Contagious Shot pierce keeps the same projectile decision on its additional target. The base probability and luck scaling are unchanged.
- 20/20, Cricket’s Body, Spoon Bender, Rubber Cement, and Proptosis compose through the existing attack evaluation path: split count, fracture, homing, bounce, and distance scaling occupy separate attack fields. Soy Milk uses the existing stat recalculation path.

### Active attack mutation pool

The explicit allowlist now has seven resources: Cricket’s Body, Spoon Bender, Rubber Cement, 20/20, Soy Milk, Proptosis, and Lord of the Pit. No other item was added.

### Files changed in this milestone

- Attack configuration and projectile behavior: `attacks/attack_data.gd`, `attacks/bullet.gd`.
- Player stat ordering and Lord of the Pit state: `player/systems/stat_evaluation_system.gd`, `player/player.gd`.
- Pool: `world/shop_stand.gd`.
- New resources/effects: `items/data/soy_milk.tres`, `items/data/proptosis.tres`, `items/data/lord_of_the_pit.tres`, `items/effects/soy_milk_effect.gd`, `items/effects/proptosis_effect.gd`, `items/effects/lord_of_the_pit_effect.gd`, `items/effects/lord_of_the_pit_runtime.gd`, `items/effects/lord_of_the_pit_aura.gd`.
- Deterministic smoke coverage: `tests/demo_economy_smoke_test.gd`.
- Guidance: `AGENTS.md`.

### Checks run

- Godot 4.7.2 headless editor scan/import completed without GDScript parse errors. It still reports the environment’s certificate-store and read-only Steam editor-settings warnings.
- `godot --headless --path . --quit-after 240 res://tests/demo_economy_smoke_test.tscn` — **PASS**. In addition to the prior economy checks, verifies Soy Milk’s 20% result after 20/20 and stable recalculation; four-way base attack compatibility; combined 20/20, Cricket’s Body, Spoon Bender, Rubber Cement, and Proptosis attack fields; Proptosis damage/size at zero and half transition distance; one-generation fragments inheriting the infection result; and Lord of the Pit ignoring Bush/Grass while keeping wall/enemy mask bits and restoring the original mask.
- `git diff --check` — **PASS** (line-ending normalization warnings only).

### Remaining validation and scope

The tests inspect collision masks and visual node properties headlessly; they do not establish visible aura/shadow quality or prove physical passage through obstacles in a rendered game. Live controls and close-versus-long-range combat still need manual in-game validation. No Almond Milk, Brimstone, Continuum, Technology, Technology Zero, additional content, rooms, or bosses were added. This milestone is complete; stop here.

## Hito 3: integration and demo preparation

**Status: implemented and statically validated with Godot 4.7.2 headless checks; visual gameplay validation remains pending.**

### Integration corrections

- Kept the run at **3/3 health**, **8 DNA**, and **4 base projectiles**. Infection is rolled per projectile at **5%**, with the existing luck adjustment up to 50%. Infected projectiles stay green and keep normal damage while applying infection.
- Kept one physical pickup per enemy (normal value **1**, infected value **2**); a pickup heals one health when missing it, then converts its remaining value to DNA. Full-health pickups convert their full value.
- Consolidated 20/20 with the four-way base spread: it now adds one nearby partner trajectory to each base trajectory, for **8 paired projectiles** total, while retaining its existing **20% damage reduction**. Soy Milk's stat multipliers remain post-additive and do not accumulate on recalculation. Cricket's Body fragments inherit infection and Proptosis distance progress, and remain limited to one generation. Spoon Bender homing, Rubber Cement bounce limits, and Lord of the Pit layer behavior remain on the existing projectile/collision systems.
- Steam Sale is applied to the stand's base price first; Lab Coupon subtracts one DNA from one purchased offer and consumes one use. A purchase raises the stand's undiscounted base price, so the same coupon is not applied again to future offers.

### Floor configuration

- `WorldDungeonRandom` now reads explicit per-floor `FloorConfiguration` resources and keeps its linear Gacha/Shop → combat → boss path.
- Floors **1 and 2** explicitly use the existing `family_one` room templates and boss template. Floors **3 and 4** are registered as empty `family_two` placeholders; no rooms, enemies, or bosses were fabricated.
- A transition is rejected while the next floor lacks complete content. The current floor and DNA remain unchanged, and shop offers/prices do not reset until a configured transition can proceed. The demo currently cannot advance from floor 2 until the designer supplies family two and boss content.

### Main files changed in Hito 3

- Attack pairing and emission: `items/data/twenty_twenty.tres`, new `attacks/paired_volley_effect.gd`, `player/systems/projectile_system.gd`.
- Floor registration and transition guard: new `world/floor_configuration.gd`, `world/floor_configurations/floor_01.tres` through `floor_04.tres`, `world/world_dungeon_random.gd`, `world/world_dungeon_random.tscn`.
- Reproducible checks: `tests/demo_economy_smoke_test.gd`.
- Guidance and this status: `AGENTS.md`, `docs/implementation/AGENT_CONTEXT.md`, `docs/implementation/PLAYTEST_MATRIX.md`, `docs/implementation/backlog.md`, `docs/implementation/DEMO_PLAN.md`.

### Checks and validation status

- Godot 4.7.2 headless editor scan/import completed filesystem scan and script-class registration without project parse errors. The Steam installation reported its certificate-store and read-only editor-settings warnings.
- `godot --headless --path . --quit-after 240 res://tests/demo_economy_smoke_test.tscn` — **PASS**. Covers start stats, infection chance/luck and infected damage, drops/healing/DNA, shop allowlists/purchase guard/independent prices/restock, Steam Sale + one-use Lab Coupon, run reset safety, 20/20 eight-shot pairing and damage, existing attack composition, Proptosis, infection inheritance, Lord of the Pit mask restoration, floor family assignments and blocked empty floors.
- `godot --headless --path . --quit-after 120` — main scene starts without gameplay script errors in captured output.
- `git diff --check` — **PASS** (Git reports existing LF normalization warnings).
- These are static and headless checks only. Projectile tint, aura/shadow readability, bounce/homing in a rendered match, room transitions, and the shop's in-game presentation have not been visually validated.

### Pending content and manual validation

- Designer content pending: room family two and a boss scene for floors 3 and 4. No fallback duplication is used.
- One consolidated in-game checklist: (1) start/restart and verify 3/3 health, 8 DNA, four base tears; (2) fire repeatedly and inspect 5% green proc shots still damaging/infecting, then compare luck; (3) kill normal/infected enemies and verify a single pickup worth 1/2, healing-first conversion, and no duplicate pickup payout; (4) buy at each shop stand, verify its offer changes and only its price rises, test insufficient DNA, Steam Sale, one Lab Coupon per floor, floor reset and DNA preservation; (5) acquire Soy Milk, 20/20, Cricket's Body, Spoon Bender, Rubber Cement, Proptosis, and Lord of the Pit in combinations and observe cadence/damage, paired volley, bounded fragments, imperfect homing, wall bounce, distance scaling, infection inheritance, and bush passage while walls/enemies still block; (6) clear the boss on floor 1 and confirm configured floor 2 starts with retained DNA and reset shop state; (7) confirm floor 2 → 3 reports missing content and leaves state unchanged until family two is authored.

Hito 3 is complete; stop before adding new mutation items or designing future floors.

## Hito 4: coherencia del combate, enemigos e infección

**Estado: implementado y validado con smoke test y arranque headless; validación visual en Godot pendiente.**

### Cambios del hito

- La selección normal de enemigos ahora es una allowlist explícita en `world/world_dungeon_random.gd`: Bat, Bully, Globin, Host, Nerd, Pooter y Rapper. Charger queda excluido porque `start_attack()` está vacío; Hopper solo hereda el comportamiento base y no implementa movimiento/ataque; Mulligan carece de ataque. Sus escenas y recursos se conservan.
- La infección multiplica la velocidad efectiva una sola vez, sin sustituir modificadores de dificultad o variación. El cálculo visual conserva los colores de estado del enemigo y los combina con la infección; Host mantiene visible el verde al alternar abierto/cerrado.
- Enemigos, drops, efectos de impacto/muerte y proyectiles se asocian a su habitación. Al desactivar una habitación se limpian sus proyectiles. Los proyectiles caducan por alcance o vida útil; proyectiles, fragmentos, homing y explosiones no afectan enemigos de otra habitación. Los fragmentos conservan la decisión de infección resuelta y sus límites de generación.
- La lista de puntos de aparición considera solo `Marker2D`, evitando confundir Bush/Grass bajo el nodo `SpawnPoints` con marcadores. Se comprobó que los cinco puntos de las plantillas de combate 1–5 no intersectan las capas de pared/obstáculo consultadas.
- Las máscaras de Bat y Globin incluyen paredes, enemigos y obstáculos; Lord of the Pit mantiene su comportamiento de atravesar únicamente obstáculos configurados y restaurar la máscara original.
- No se cambió la economía: salud 3, ADN inicial 8, cuatro proyectiles base y una recogida física normal/infectada de valor 1/2 con curación prioritaria.

### Archivos principales de Hito 4

- `world/world_dungeon_random.gd`, `world/room.gd`, `world/grass.gd`.
- `enemies/enemy_base.gd`, `enemies/host_enemy.gd`, scripts y escenas de enemigos seleccionados.
- `attacks/bullet.gd`, `attacks/beam_segment.gd`, `attacks/lob_burst_projectile.gd`, y los proyectiles especializados de `attacks/`.
- `player/systems/projectile_system.gd`, `player/systems/weapon_system.gd`.
- `tests/demo_economy_smoke_test.gd`.
- Guía y documentación: `AGENTS.md`, `docs/implementation/AGENT_CONTEXT.md`, `docs/implementation/PLAYTEST_MATRIX.md`, `docs/implementation/backlog.md`.

### Comprobaciones y estado de validación

- Godot 4.7.2 Steam, análisis/importación headless del editor — completado sin errores de parseo de scripts. El proceso muestra avisos del almacén de certificados y no puede guardar preferencias en la instalación Steam de solo lectura.
- `godot --headless --path . --quit-after 360 res://tests/demo_economy_smoke_test.tscn` — **PASS**. Incluye economía y tienda previa, allowlist (y conserva Hopper como recurso), colisiones de roster, infección única/feedback Host, cinco plantillas de aparición, drop físico único, aislamiento entre habitaciones, caducidad y limpieza de proyectiles.
- `godot --headless --path . --quit-after 120` — **PASS**, escena principal arranca sin errores de gameplay en la salida capturada.
- `git diff --check` — **PASS**, con avisos de normalización LF/CRLF.
- El smoke test termina con un aviso de 2 instancias ObjectDB y un recurso retenidos (AudioStream); no impide PASS y no se amplió el alcance para perseguir el aviso. También aparecen avisos del entorno por `user://logs` y certificados.

### Lista manual consolidada pendiente

1. Inicia y reinicia una partida: verifica 3/3 de salud, 8 ADN y cuatro proyectiles base; dispara hasta observar proyectiles infectados verdes que también dañan e infectan.
2. Mata enemigos normales e infectados; recoge cada drop con salud incompleta y completa. Comprueba una recogida física por enemigo, curación prioritaria y conversión del valor sobrante en ADN.
3. En la tienda, revisa objeto, efecto y precio de los tres puestos; prueba saldo insuficiente, compra y reabastecimiento. Confirma precios independientes (3/5/8 iniciales, solo sube el puesto comprado), Steam Sale y Lab Coupon de un solo uso.
4. Tras el cambio configurado de planta, verifica que el ADN se conserva, las ofertas se renuevan, los precios vuelven a 3/5/8 y el cupón se repone. Comprueba que la transición a la planta 3 incompleta queda bloqueada sin alterar el estado.
5. Prueba Cricket's Body, Spoon Bender, Rubber Cement, 20/20, Soy Milk, Proptosis y Lord of the Pit por separado y combinados; observa daño/cadencia, pareja de disparos, fragmentación limitada, homing, rebote, escalado por distancia e infección heredada.
6. Recorre habitaciones y comprueba que no quedan proyectiles de la anterior, no dañan enemigos ajenos y vencen por alcance/tiempo; que efectos/inventario no se duplican. Revisa los siete enemigos activos, su comportamiento infectado, el feedback de Host, los puntos de aparición y que Lord of the Pit solo permite atravesar Bush/Grass, manteniendo paredes y restaurando la máscara.

No se ha validado visualmente ningún efecto ni tránsito en una ventana de Godot. Hito 4 queda cerrado aquí; no se inicia el siguiente hito.

## Hito 5: cierre funcional del catálogo activo

**Estado: implementado y validado con el smoke test económico y arranque/análisis headless; validación visual manual pendiente.**

### Catálogo y compatibilidad

- Los tres pools siguen siendo allowlists exactas de 5 Adaptaciones, 5 objetos de Economía/Infección y 7 Mutaciones mayores. El smoke comprueba los 17 IDs, sus recursos, descripciones y scripts de efecto conectados. Los recursos no listados permanecen conservados y desactivados.
- Las cinco Adaptaciones usan el evaluador de estadísticas que restablece desde la base antes de aplicar efectos; Soy Milk continúa al final de los efectos aditivos. La comprobación recalcula stats para validar que el multiplicador no se acumula.
- 20/20 conserva el disparo de ocho proyectiles a partir de cuatro trayectorias, con reducción de daño del 20%. Soy Milk no altera el conteo de fragmentos de Cricket's Body. Los fragmentos creados en la prueba combinada conservan homing de Spoon Bender, rebotes acotados de Rubber Cement y progreso de tamaño/daño de Proptosis, y no pueden volver a fragmentarse.
- El disparo original resuelve infección una vez y los fragmentos heredan el resultado resuelto. Patient Zero filtra candidatos al cuarto de origen, y omite enemigos ya infectados; así no selecciona enemigos inactivos/ajenos al cuarto.

### Defectos corregidos

- Green Bounty antes acreditaba ADN directamente al matar, evitando que su recompensa participara en la curación prioritaria de los drops. Ahora añade su recompensa al valor de la única recogida física: su configuración actual suma 1 al drop normal y 3 al drop infectado (valor base 1/2 más `drops_per_kill = 1` e `infected_bonus = 2`). Al recogerla se cura primero y el valor restante pasa a ADN.
- Patient Zero antes buscaba en la escena entera y podía elegir un enemigo de otra habitación. El evento de muerte ahora incluye su habitación, y Patient Zero limita la propagación a enemigos vivos, no infectados y del mismo cuarto activo.
- Steam Sale/Lab Coupon, reabastecimiento/precio independiente, reset de planta y compras con saldo ya tienen cobertura reproducible en el smoke previo; no se cambiaron sus reglas ni los precios.

### Archivos principales de Hito 5

- Efectos y recursos: `items/effects/gain_drops_on_kill_effect.gd`, `items/effects/gain_drops_on_kill_runtime.gd`, `items/effects/patient_zero_runtime.gd`, `items/data/green_bounty.tres`.
- Evento de muerte y recogida: `enemies/enemy_base.gd`, `world/drop.gd`.
- Pools y compatibilidad cubierta: `world/shop_stand.gd`, `attacks/bullet.gd`, `attacks/attack_data.gd`, sistemas de stats/proyectiles, recursos activos de `items/data/`.
- Pruebas y documentación: `tests/demo_economy_smoke_test.gd`, `docs/implementation/DEMO_PLAN.md`.

### Comprobaciones

- Godot 4.7.2: `--headless --path . --quit-after 480 res://tests/demo_economy_smoke_test.tscn` — **PASS**. Verifica listas exactas, recursos/efectos conectados, compatibilidad de mutaciones y fragmentos, Green Bounty → drop único → curación/DNA, Patient Zero sin cruce de habitación ni reinfección, economía y tienda anteriores.
- Godot 4.7.2: análisis/importación headless del editor — terminó sin errores de parseo. La instalación Steam no puede guardar sus preferencias en Program Files y muestra el aviso del almacén de certificados.
- Godot 4.7.2: `--headless --path . --quit-after 120` — **PASS**, arranque de escena principal sin errores de gameplay en la salida capturada.
- `git diff --check` — **PASS**; quedan avisos de normalización LF/CRLF en archivos preexistentes/modificados.
- El smoke sigue mostrando el aviso de 2 instancias ObjectDB y 1 recurso retenidos al salir, además de avisos de entorno para `user://logs` y certificados. El resultado de prueba termina en **PASS**.

### Lista manual consolidada pendiente

1. Inicia y reinicia: confirma 3/3 de salud, 8 ADN, cuatro disparos base y procs de infección verdes que también dañan e infectan.
2. Mata enemigos normales/infectados y recoge con salud completa e incompleta. Verifica un drop por enemigo, curación prioritaria y conversión del sobrante a ADN; compra Green Bounty y repite, comprobando el mayor valor en el mismo drop físico.
3. Prueba Patient Zero y Contagious Shot: la propagación de Patient Zero debe afectar un enemigo elegible de la misma habitación, nunca uno de otra/inactiva ni reinfectar al ya infectado; los procs del disparo deben poder alcanzar un segundo objetivo.
4. Revisa en los tres puestos nombre, efecto y precio; prueba saldo insuficiente, compra y reabastecimiento, incremento solo del puesto comprado, Steam Sale, un Lab Coupon por planta, y transición configurada con ADN conservado y precios/ofertas renovados.
5. Compra las 17 ofertas disponibles. En especial combina Soy Milk + 20/20, Soy Milk + Cricket's Body, Cricket's Body + Spoon Bender, Cricket's Body + Rubber Cement y Proptosis + Cricket's Body; observa conteo, cadencia/daño, homing, rebotes limitados, fragmentación no recursiva, progreso de Proptosis e infección heredada.
6. Obtén y retira Lord of the Pit mediante el flujo de inventario disponible; verifica que solo permite atravesar Bush/Grass configurados y restaura la máscara original. Al cambiar de habitación, verifica limpieza de proyectiles y ausencia de daño cruzado.

Esta lista aún no se ha ejecutado visualmente dentro de Godot. Hito 5 queda cerrado aquí; no se inicia el siguiente.

## Hito 6: tres jefes nuevos y progresión de encuentros

**Estado: implementado, smoke test y arranque headless completados; validación visual pendiente.**

### Encuentros y valores

- `FloorConfiguration` ahora lleva una escena de jefe explícita. La sala de jefe común conserva sus recursos históricos, pero `Room.set_boss_scene()` reemplaza su selección de enemigo al generar el encuentro.
- Planta 1: Rapper. Planta 2: Charger Boss. Planta 3: Summoner Boss. Planta 4: Artillery Boss. Las plantas 3 y 4 solo registran la escena de jefe; continúan sin gacha/sala de jefe/plantillas de combate, por lo que `has_content()` las mantiene bloqueadas y no se usan sustituciones.
- **Charger Boss:** 55 de salud, daño de contacto 2; busca alinearse, avisa durante 0,75 s, carga a velocidad 340 por hasta 0,55 s y recupera durante 1,1 s. Si una colisión o el límite interior corta la carga, entra en recuperación inmediatamente.
- **Summoner Boss:** 48 de salud, 24 de velocidad; se mantiene a distancia, dispara proyectiles dirigidos con aviso breve e intenta invocar un Pooter cada 4,5 s. Máximo configurable de 3. Usa `Marker2D` ya existentes (o el marcador central existente si no hay puntos), y una consulta física rechaza paredes, obstáculos, jugador y enemigos. Al morir deja de invocar, limpia sus secundarios y sus disparos.
- **Artillery Boss:** 52 de salud, 22 de velocidad; mantiene distancia y avisa antes de alternar abanicos dirigidos de 3 proyectiles: abanico estrecho de ±4° y dispersión limitada de ±16°. Dispara a 1,25 de daño y velocidad 175. Al morir limpia sus proyectiles hostiles.
- Los tres reutilizan `EnemyBase`, Hurtbox/Hitbox, sala y proyectiles actuales. Sus estadísticas, daño y cadencias son exportados/configurables. Utilizan sprites existentes con tintes sencillos; no se añadieron ataques radiales, rayos, áreas persistentes ni recursos de arte.

### Archivos principales de Hito 6

- Nuevos jefes: `enemies/charger_boss.gd` + `.tscn`, `enemies/summoner_boss.gd` + `.tscn`, `enemies/artillery_boss.gd` + `.tscn`.
- Progresión y soporte: `world/floor_configuration.gd`, `world/floor_configurations/floor_01.tres` a `floor_04.tres`, `world/world_dungeon_random.gd`, `world/room.gd`, `enemies/enemy_base.gd`.
- Cobertura reproducible: `tests/demo_economy_smoke_test.gd`.

### Comprobaciones y límites

- Godot 4.7.2 `--headless --editor --quit` — análisis/importación y registro de clases completados sin errores de script. Se repitió después de añadir los tres scripts.
- Godot 4.7.2 `--headless --path . --quit-after 900 res://tests/demo_economy_smoke_test.tscn` — **PASS**. Comprueba configuración de los cuatro jefes y bloqueo de plantas incompletas; reemplazo del Rapper baked por Charger; fase de señal/carga/recuperación; invocación segura, límite 3 y limpieza de secundarios; abanicos diferenciados de tres disparos y limpieza de proyectiles hostiles.
- Godot 4.7.2 `--headless --path . --quit-after 180` — **PASS**, escena principal iniciada sin errores de gameplay en la salida capturada.
- `git diff --check` — **PASS**, con avisos de normalización LF/CRLF preexistentes.
- El smoke continúa mostrando el aviso de recursos ObjectDB/AudioStream retenidos al cerrar y advertencias de logs/certificados del entorno Steam; termina en **PASS**.
- No se ha validado visualmente la legibilidad de señales, el ritmo real, la colisión del Charger contra paredes, ni la experiencia de los encuentros en ventana. Las plantas 3 y 4 no pueden recorrerse hasta que existan sus plantillas de habitación; sus jefes quedan registrados y sus escenas se prueban en el smoke.

### Prueba manual consolidada pendiente

1. Inicia/reinicia y confirma 3/3 de salud, 8 ADN, cuatro disparos, infección visual y daño normal; recoge drops normales/infectados con/sin Green Bounty y verifica curación prioritaria.
2. Prueba Patient Zero/Contagious Shot en un mismo cuarto y entre cuartos; revisa que la tienda mantenga pools, precios independientes, descuentos y renovación al avanzar a la planta 2.
3. En planta 1, completa el encuentro Rapper y valida la transición. En planta 2, prueba la señal previa, carga, límites de sala, daño y recuperación vulnerable del Charger Boss.
4. Prueba Summoner Boss en una sala con puntos existentes: distancia, proyectiles anunciados, hasta tres Pooters, posiciones libres de obstáculos y limpieza de secundarios/proyectiles al morir.
5. Prueba Artillery Boss: aviso, abanico estrecho seguido de dispersión, daño/cadencia, límites de sala y limpieza de disparos al morir.
6. Durante los jefes, comprueba proyectiles normales/infectados, infección una sola vez, muerte/recompensa y fin del encuentro. Verifica que planta 2 → 3 siga bloqueada y no cambie el saldo, precios u ofertas.

Esta prueba no se ha ejecutado visualmente. Hito 6 queda cerrado; no se inicia el siguiente.

## Recuperación de integridad del proyecto — Godot 4.7.2 (2026-10-27)

### Hallazgos y recuperación

- Se confirmó que el workspace abierto es este repositorio y que la rama efectiva es `CodexRefactorDemo`; la solicitud de recuperación mencionaba `ItemsRefactor`. No se cambió de rama. Se conservaron la modificación local de `project.godot` a Godot 4.7 y los archivos sin seguimiento que ya existían.
- El `HEAD` disponible contenía marcadores de conflicto literales en scripts de ejecución y datos del jugador, además de carecer de scripts, escenas y recursos requeridos por referencias del proyecto. Se resolvieron los conflictos combinando los comportamientos necesarios para el runtime y se recuperaron dependencias selectivas desde el historial local, sin checkout ni reset de ramas.
- Se recuperaron las dependencias de EventBus, estado de infección, hitbox, evaluación de stats/ataque, inventario y efectos; escenas de transición, salas y UI; recursos de ataque y arte que faltaban. Se conservaron recursos antiguos y la configuración incompleta de plantas 3–4 permanece bloqueada explícitamente.
- Se corrigieron detalles encontrados por el smoke: nodo `SpawnPoints` ausente, etiquetas de instancias editables inválidas en dos plantillas y daño entero que truncaba el valor fraccionario de Proptosis. El jugador y la UI usan `player/player_base_stats.tres` (3/3, velocidad 120, daño base 1); el recurso histórico `player/player_stats.tres` se conserva.

### Comprobaciones de recuperación

- Godot 4.7.2 Steam, `--headless --path . --editor --quit`: importación y registro de clases finalizados sin errores de parseo.
- Godot 4.7.2 Steam, `--headless --path . --quit-after 180`: arranque headless de la escena principal, código de salida 0.
- Godot 4.7.2 Steam, `--headless --path . --quit-after 900 res://tests/demo_economy_smoke_test.tscn`: **PASS**; cubre economía, pools y efectos, combate/proyectiles, drops y jefes existentes.
- `git diff --check`: sin errores de whitespace. Solo presenta avisos de normalización CRLF/LF para las configuraciones de plantas 1 y 2.
- Búsqueda estática de marcadores `<<<<<<<`, `=======` y `>>>>>>>` en scripts, escenas y recursos: sin coincidencias. El análisis de referencias `res://` deja solo dos rutas construidas dinámicamente, correspondientes a recursos presentes.

### Limitaciones y procedencia

- Las tres comprobaciones de Godot son headless: no validan legibilidad visual, experiencia de juego ni comportamiento manual en ventana. La validación visual queda pendiente.
- Godot muestra avisos de entorno sobre certificados raíz, escritura de logs `user://` y preferencias de editor dentro de la instalación Steam. El smoke termina en **PASS**, aunque informa de dos instancias ObjectDB y un recurso retenidos al salir.
- La evidencia del repositorio confirma que el `HEAD` inspeccionado tenía conflictos y que la rama efectiva no coincide con la mencionada en la solicitud. No hay un log reproducible de la sesión previa que explique por qué sus comprobaciones se consideraron correctas; no es posible atribuir esa discrepancia con certeza.

La recuperación queda limitada a restaurar integridad y ejecutar estas comprobaciones; no inicia un nuevo hito de contenido.

## Estabilización técnica y compatibilidad Godot 4.8

**Estado: implementado y validado con Godot 4.8 estable en modo headless; validación visual y de gameplay pendiente.**

### Cambios

- `project.godot` declara ahora la feature `4.8`. La guía oficial de migración 4.7→4.8 no identifica cambios de API usados por los scripts o recursos revisados; no se cambiaron APIs por estilo ni ajustes de render/physics.
- `BeamSegment.setup_segment()` conserva la duración configurada, pero arranca `LifeTimer` cuando el nodo ya está listo en el árbol. Si se configura después de `_ready()`, el timer también arranca de inmediato. Al desactivarse su sala, se dispone por la misma ruta de destrucción del proyectil.
- `ProjectileSystem` reutiliza RemoteOrb solo si sigue válido, no está en cola de borrado y pertenece a la sala activa actual (o a la escena raíz cuando no hay sala activa). Al salir del árbol se limpia la referencia si aún apunta a esa instancia.
- ReturningBlade ya se añade al grupo de proyectiles de la sala y `Room.deactivate()` lo pone en cola de borrado; una regresión verifica esa transición sin añadir una segunda arquitectura de ownership.
- La búsqueda de objetivos de homing, las explosiones de tears/BeamSegment y la propagación normal de Patient Zero consultan los enemigos hijos de la sala propietaria. Los recorridos de escena quedan como respaldo para proyectiles o eventos sin sala. `Room.find_active_room()` usa el grupo `rooms` limitado a la escena actual.
- El smoke existente incorpora regresiones de duración de BeamSegment, RemoteOrb nuevo inmediatamente después de cambiar de sala, reutilización en la misma sala y limpieza de ReturningBlade.

### Límites pendientes

- Este checkout no contiene `TempStatBuffOnKillRuntime`, Berserker Gland, Frenzy Organ, Infected Rush, Infestation ni `CompanionFormationRuntime`; no hay implementación/configuración actual que permita corregir esos comportamientos sin recuperar contenido ausente.
- `returning_blade.tscn`, `expanding_ring.tscn`, `remote_orb.tscn`, `orbit_shot.tscn` y `lob_burst_projectile.tscn` tienen Sprite2D sin textura. Los recursos presentes no ofrecen una asignación inequívoca para cada ataque; sus visuales siguen pendientes de assets adecuados.
- La solicitud dependía también de `INFECT_MASTER_CONTEXT_PROMPT.md`, que no está en el checkout ni entre los adjuntos accesibles de esta sesión.
- No se introdujo un registro global de enemigos: los consumidores con contexto de sala usan sus hijos directamente y el fallback recursivo se reserva para los casos sin sala.

### Comprobaciones

- Godot 4.8 estable `4.8.stable.steam.6b1d9928d`: `--headless --path . --editor --quit` — exit code 0; importación y registro de clases completados. Godot notificó que no pudo leer el almacén de certificados ni escribir caché/preferencias dentro de la instalación Steam.
- Arranque headless de la escena principal (`--headless --path . --quit-after 120`) — exit code 0. Godot no pudo escribir los logs `user://` en el entorno de ejecución.
- Smoke económico (`--headless --path . res://tests/demo_economy_smoke_test.tscn --quit-after 1200`) — `demo_economy_smoke_test: PASS`, exit code 0. Incluye las regresiones descritas arriba. Emitió la advertencia esperada de configuración ausente para planta 3 y avisos de sincronización de navegación 2D.
- `git diff --check` — exit code 0 tras retirar únicamente la línea vacía extra al final de `world/templates/gacha_room_template.tscn`. Permanecen avisos de normalización CRLF/LF en configuraciones de plantas modificadas previamente.
- El modo headless no valida la apariencia de ataques ni el feel del combate.

## Optimización acotada de Patient Zero

- La señal de muerte ya incluye la habitación de origen. Cuando esa habitación existe, Patient Zero ahora busca candidatos solo bajo `Room/Enemies`; la búsqueda recursiva de escena queda como respaldo para eventos sin habitación.
- Esto elimina un recorrido de toda la escena en cada muerte infectada normal y conserva el aislamiento por habitación. No requiere perfilado ni caché global de enemigos.
- El smoke existente ya comprueba que un objetivo no infectado de la sala de origen se contagia y que un enemigo más cercano de otra sala permanece intacto.
- Estado: implementado y validado automáticamente por el smoke; la frecuencia percibida de activación sigue pendiente de gameplay manual.
- La última ejecución del smoke terminó en `PASS`; Godot informó de dos instancias ObjectDB y un recurso retenidos al salir. No se investigaron porque no bloquean la prueba y no se ha atribuido su origen.

## Resolución de salas y objetivos de combate

- `Room.find_active_room()` ahora consulta el grupo `rooms` y descarta nodos fuera de la escena actual. Así evita recorrer todos los nodos de la escena desde rutas que pueden ejecutarse varias veces por salva.
- Las explosiones de BeamSegment usan los enemigos de su sala propietaria, igual que los tears y Patient Zero. El fallback a búsqueda de escena queda para proyectiles sin sala.
- El smoke comprueba la resolución de la sala actual y que los candidatos de BeamSegment no incluyan enemigos de otra sala.
- Estado: implementado y validado por importación y smoke de Godot 4.8. El smoke confirma los contratos añadidos y vuelve a informar de dos instancias ObjectDB y un recurso retenidos al salir, igual que antes de añadir los fixtures de búsqueda; su origen previo no se ha atribuido.

## Reparaciones de Grass, salas y deltas de estadísticas

- Grass ahora tiene un cuerpo estático en la capa de obstáculos (capa 7). Los proyectiles ya consultaban esa capa, por lo que las lágrimas enemigas se detienen en la hierba; solo los hitboxes de facción jugador la destruyen. El humo comprueba la capa y que impactos de facción enemy/player tengan resultados distintos. La apariencia y el paso por la hierba rota requieren prueba en ventana.
- Las salas ignoran enemigos ya marcados para borrado al calcular si el encuentro sigue activo. El smoke reproduce la ruta del Globin negro: al morir genera un Nerd (configurado en `globin_enemy.tscn`), así que la sala debe seguir cerrada; tras matar al Nerd, la sala se marca despejada incluso antes de vaciar la cola de borrado.
- Host también tiene una ventana de invulnerabilidad: solo recibe daño cuando está abierto; alterna cada dos segundos. Esto puede parecer un enemigo que no muere, pero no bloquea la detección de despeje cuando finalmente muere.
- StatsUI compara las estadísticas antes/después de cada recálculo y muestra temporalmente deltas firmados en verde/rojo; Fire Rate invierte la regla porque una reducción del intervalo mejora la cadencia. El valor total del HUD sigue reflejando las estadísticas actuales. El smoke comprueba deltas positivos y negativos; su posición/legibilidad visual queda pendiente.
- `floor_03.tres` y `floor_04.tres` ya están en el array de `world_dungeon_random.tscn` y asignan, respectivamente, Summoner y Artillery como jefe. Para desbloquear cada piso falta asignar `gacha_room_template`, `combat_room_templates` (al menos una plantilla; el generador elige cuatro encuentros con reemplazo) y `boss_room_template`. `room_family_id` es metadato y no crea ni busca plantillas automáticamente.
- Ataques sin textura por nombre: `returning_blade.tscn`, `expanding_ring.tscn`, `remote_orb.tscn`, `orbit_shot.tscn` y `lob_burst_projectile.tscn`. No se les asignó arte arbitrario.

### Estado vigente tras la configuración temporal de pisos

- `floor_03.tres` reutiliza las plantillas de gacha, combate y jefe del piso 1; `floor_04.tres` reutiliza las del piso 2. Conservan Summoner y Artillery como sus jefes. Las notas históricas anteriores que describen pisos 3–4 bloqueados quedan superadas por esta configuración temporal.
- Las diferencias de estadísticas aparecen ahora junto a la línea HUD correspondiente, no en el centro. El HUD también muestra Bullet Speed y Luck para que sus deltas tengan una referencia visible.
- El smoke emite el `Hurtbox.hurt` de Globin/Bat/Nerd, atraviesa el signal deferred de daño y verifica que Globin genere Nerd, que la sala espere a Nerd y que se despeje tras su muerte.
- La causa del Nerd invisible era asignar su `global_position` antes de añadirlo a la sala; en pisos desplazados se sumaba dos veces el offset de sala. Ahora se añade primero y luego se restaura la posición global del Globin.
- Prueba manual pendiente: verificar que las lágrimas enemigas choquen con Grass, las lágrimas del jugador lo destruyan, las unidades puedan pasar después, y que los deltas se lean junto a sus valores en juego.

## Ajustes de legibilidad y ritmo del Charger (2026-10-27)

- **Implementado:** los deltas del HUD usan fuente de 7 px, colores menos saturados y se colocan más cerca del área numérica de la estadística.
- **Implementado:** Charger ahora deambula durante un intervalo aleatorio de 5–8 s antes de telegrafiar y cargar; mantiene la señal, la carga limitada y la recuperación existentes.
- **Pendiente de gameplay validado:** revisar visualmente la alineación/contraste de los deltas y confirmar que el nuevo ritmo del Charger se siente ocasional y que su deambular se mantiene dentro de la sala. No se ejecutó Godot ni el smoke en este cambio.

## Integración inicial de referencias visuales (2026-10-27)

- Cinco escenas de ataque ahora tienen sprites de región asignados desde las hojas de referencia; ExpandingRing usa una textura SVG de anillo propio para evitar deformar una lágrima. Las escenas conservan sus scripts y colisiones.
- Charger y el jefe configurado para planta 4 usan hojas de Delirium y Baby Plum; se animan los primeros ocho frames de la primera fila. La hoja de Baby Plum se recortó a su región de animación 512×448 para excluir título y retrato grande. Baby Plum conserva el patrón de ataque Artillery.
- RemoteOrb pulsa su escala, OrbitShot rota visualmente y LobBurstProjectile crece durante el vuelo. ReturningBlade rota con su lógica existente y ExpandingRing escala un anillo dedicado. No se altera daño, movimiento ni colisiones.
- FloorTransition muestra la trampilla de cadáver. El catálogo se generó desde 17 recursos `ItemData`; los 17 están en las allowlists activas de las tres tiendas.
- Importación headless y smoke existentes pasan. Validación visual pendiente. La hoja `door_01_normaldoor.png` contiene piezas de montaje, no una puerta completa compatible con el atlas y regiones actuales, así que las puertas estándar conservan su recurso probado; se preservan las variantes especiales no usadas por el generador. Poop no se integra porque actualmente no hay un prop destructible compatible en las salas.

## Regresiones visuales y pisos endless (2026-10-27)

- `attacks/bullet.tscn` recuperó su SpriteFrames original de tres AtlasTexture de `assets/tears.png`; se retiraron las referencias externas Mysterious Liquid/Cupid's Arrow del recurso crítico. `bullet.gd` mantiene el tinte verde y el infection_power sin seleccionar una animación externa. Godot 4.8 vuelve a importar y arrancar sin el error Busy.
- `world/door.tscn` conserva el atlas, las regiones y la configuración open/closed que ya usaba antes de la referencia visual experimental. El recurso de sprites de puerta de Isaac permanece en assets de referencia.
- La profundidad `Global.floor_number` ahora es ilimitada; `WorldDungeonRandom.get_floor_configuration_index()` mapea cíclicamente los slots 1–4. Profundidad 5 usa slot 1 y profundidad 9 vuelve a slot 1. La identidad de las rooms conserva la profundidad real.
- La transición mantiene el mismo jugador, inventario, salud, estadísticas, ADN y run_state_generation. Solo reinicia economía/ofertas por planta y limpia/desactiva salas anteriores. DeathScreen sigue siendo el único flujo que llama `Global.reset_run_state()`.
- El smoke recorre profundidades 2–9, comprueba los jefes por slot, conserva un item/estadísticas al pasar de 4 a 5 y comprueba la limpieza de salas anteriores.
- Pendiente: prueba interactiva de varios ciclos completos y revisión visual en ventana. El smoke es gameplay lógico headless, no verificación visual.

## Estado actual y nuevo HUD/pausa

**Implementado y validado con importación, arranque headless y smoke; validación visual/jugando pendiente.**

- `project.godot` inicia en `ui/main_menu.tscn`; `START RUN` abre la escena activa `world/world_dungeon_random.tscn`. La ruta de gachapón y el dungeon manual permanecen como recursos históricos.
- `ui/floor_hud.tscn` muestra profundidad, minimapa lineal y barra/nombre del jefe. El mapa muestra el cuarto actual y el siguiente por descubrir, retiene el avance descubierto, y distingue salas visitadas y posición actual. El estado se reinicia al generar la siguiente planta.
- La barra lee `Stats.health`/`max_health` del jefe activo en la sala de boss y desaparece al salir o despejarla.
- Escape muestra una pausa con Continue, Restart Run, Main Menu y control del volumen maestro. Escape o Continue reanudan. La pantalla de muerte permite reiniciar con Space además del botón; también permite volver al menú.
- Los 17 recursos activos tienen iconos recortados de la hoja de misceláneos. `StatsUI` organiza las adquisiciones en columnas de ocho iconos, creciendo hacia el centro y recalculando el anclaje horizontal según el viewport.
- El bloqueo de daño del jugador se aplica en `Player.take_hit()` durante 0,8 s, además de la animación que deshabilita temporalmente su hurtbox. El smoke llama la ruta repetidamente y comprueba que un segundo impacto dentro de la ventana no reduce salud.
- El smoke cubre main-menu configuration, minimapa con revelado incremental, nombre/barra de Rapper que sigue su Stats signal y ocultado fuera de la sala de boss, además de la organización en columnas.

### Archivos principales

- Menú/flujo: `project.godot`, `ui/main_menu.gd`, `ui/main_menu.tscn`, `ui/pauser.gd`, `ui/pause_menu.gd`, `ui/pause_menu.tscn`, `ui/death_screen.gd`, `ui/death_screen.tscn`, `default_bus_layout.tres`.
- HUD/mapa: `ui/floor_hud.gd`, `ui/floor_hud.tscn`, `ui/floor_minimap.gd`, `ui/stats_ui.gd`, `world/world_dungeon_random.gd`, `world/world_dungeon_random.tscn`.
- Invulnerabilidad y regresión: `player/player.gd`, `player/player.tscn`, `tests/demo_economy_smoke_test.gd`.
- Contexto actual y archivo: `README.md`, `docs/implementation/AGENT_CONTEXT.md`, `docs/implementation/backlog.md`, `docs/implementation/PLAYTEST_MATRIX.md`, `docs/archive/`.

### Comprobaciones

- Godot 4.8 headless `--editor --import` — exit code 0; el editor registró los scripts nuevos. Avisos conocidos de certificado y escritura de `user://`.
- Godot 4.8 headless `--quit-after 150` — exit code 0 al arrancar el menú de entrada.
- `--quit-after 900 res://tests/demo_economy_smoke_test.tscn` — `demo_economy_smoke_test: PASS`; comprobó progreso del mapa, boss HUD, columnas dentro del viewport, protección contra daño repetido y la lógica previa.

## Ajustes de presentación HUD y tienda

- La ficha de oferta de tienda se redujo a un panel oscuro con borde, anclado abajo a la derecha; las ofertas siguen siendo exclusivas de un solo puesto a la vez.
- El minimapa se trasladó a la esquina superior derecha. Los iconos de objetos usan columnas de seis iconos desde debajo del mapa, dejando libre la zona inferior derecha para la ficha.
- Se retiró el rótulo permanente del piso; al abrir pausa, el título muestra la profundidad actual.
- El grafo de habitaciones no se cambió: `world_dungeon_random.gd` aún genera una cadena, y la sala/minimapa no representan conexiones ramificadas. La geometría de cuatro puertas permite implementar una generación conectada reutilizando salas, pero requiere una decisión de tamaño/ramificación y cambiar tanto enlaces como descubrimiento del mapa. Queda anotado en `backlog.md`.
- Archivos: `world/shop_stand.tscn`, `ui/floor_hud.gd`, `ui/stats_ui.gd`, `ui/pause_menu.gd`, `ui/pauser.gd`, `tests/demo_economy_smoke_test.gd`, `AGENT_CONTEXT.md`, `backlog.md`.
- Godot 4.8 `--headless --path . --editor --quit` — exit code 0; el editor registró los scripts y escenas. Apareció el aviso del almacén de certificados del entorno.
- Godot 4.8 `--headless --path . res://tests/demo_economy_smoke_test.tscn --quit-after 1200` — `demo_economy_smoke_test: PASS`, exit code 0. Comprueba el mapa en la esquina superior derecha, ausencia de etiqueta persistente de piso, piso en el título de pausa y columnas de 6/6/5 iconos dentro del viewport.
- `git diff --check` — PASS. No se ha hecho comprobación visual en ventana.

## Generación de pisos ramificados y minimapa por descubrimiento

- `WorldDungeonRandom` genera de forma aleatoria entre 3 y 6 salas de combate más la tienda inicial y el jefe: 5–8 salas totales. Usa la cuadrícula cardinal y plantillas actuales; no añade escenas de habitación. Cada sala nueva se conecta a una sala previa mediante una puerta bidireccional, creando un árbol conectado con ramificaciones variables. Las puertas sin destino permanecen cerradas.
- El jefe se selecciona de una hoja aleatoria del árbol inicial, priorizando distancia de al menos tres conexiones a la tienda cuando hay candidatas y usando dos como mínimo si la forma generada no permite tres. Luego se conectan todas las salas adyacentes, así que el jefe puede tener varias entradas y no siempre es el punto más lejano.
- El minimapa coloca cada nodo en su coordenada de cuadrícula y dibuja las conexiones reales. Muestra salas visitadas y las adyacentes a ellas; las salas restantes y sus tipos no aparecen hasta descubrirlas.
- La zona del HUD se ajustó para este mapa: minimapa compacto arriba a la derecha, iconos en columnas de cuatro debajo y ficha de oferta en la esquina inferior derecha.
- Archivos principales: `world/world_dungeon_random.gd`, `world/room.gd`, `ui/floor_minimap.gd`, `ui/floor_hud.gd`, `ui/stats_ui.gd`, `world/shop_stand.tscn`, `tests/demo_economy_smoke_test.gd`, `docs/implementation/AGENT_CONTEXT.md`, `docs/implementation/PLAYTEST_MATRIX.md` y `docs/implementation/backlog.md`.
- Godot 4.8 headless: el smoke `res://tests/demo_economy_smoke_test.tscn` terminó con `demo_economy_smoke_test: PASS`. Incluye límites de tamaño, posiciones únicas, estructura conectada, revelado inicial, conexiones recíprocas de puertas y slots de jefe por planta. Se mantienen los avisos ambientales de certificado, escritura de logs, sincronización de navegación 2D y recursos retenidos al salir.
- Falta validación en ventana de Godot de escala/legibilidad del mapa, cobertura de salas en la topología y sensación de navegación. El test no comprueba el dibujo real en pantalla.

## Ajustes de HUD, enlaces entre habitaciones y volumen inicial

- Los iconos adquiridos ahora calculan su coordenada respecto al origen real del `StatsUI`, evitando que el margen izquierdo del nodo raíz los empuje fuera de pantalla. El ADN se trasladó al espacio bajo los corazones y sobre la estadística de daño.
- La generación enlaza cada pareja de salas que ocupe celdas cardinales contiguas, incluida la sala del jefe. Esto permite pasar directamente entre ramas que se tocan y crea circuitos donde la geometría los produce; el minimapa recibe los mismos enlaces.
- El bus Master inicia a `-10 dB` (aprox. 32 % de amplitud lineal), manteniendo el control de volumen en pausa.
- Pruebas: `demo_economy_smoke_test.tscn` PASS; verifica iconos dentro del viewport con StatsUI desplazado, ADN bajo salud, vecinos contiguos enlazados, puertas recíprocas y volumen inicial reducido. Importación de editor y `git diff --check` PASS. No se validó visualmente en ventana.
- El jefe se elige inicialmente como extremo de rama, pero puede tener más de una entrada si otras habitaciones quedan adyacentes. El smoke verifica ese caso geométrico.
- El cambio de habitación ahora aplica un bloqueo de transición inmediato de 0,45 s y ubica la aparición 105 px hacia el interior desde la puerta de origen. Se eliminó la espera que podía dejar al jugador atravesando otra área durante el cooldown. Al desactivar, una sala cierra sus puertas; las salas inactivas dejan de actualizar su estado de puertas.
- El smoke también simula un cruce horizontal, comprueba posición segura en el destino e intenta el cruce inverso durante el bloqueo; no rebota. Validación headless, no prueba de input físico real.
- Presentación actual para probar: iconos de 12 px con hasta ocho por columna, ficha inferior derecha de 114×69 px con fuente de 7 px y ADN en el hueco bajo la vida. El smoke comprueba límites de iconos y posición del ADN, pero la lectura del texto reducido queda pendiente de prueba visual.
- La puerta ahora conserva temporalmente el cuerpo que entró durante el cooldown. Al liberarse el bloqueo, si continúa en el área y su velocidad apunta hacia fuera, ejecuta la transición aunque no haya una nueva señal `body_entered`. La lista de iconos usa hasta ocho por columna.

## Ajustes de aparición, protección de transición y menú inicial

- El marcador de salida de cada puerta se acercó desde 105 a 80 px. Como las puertas tienen orientación cardinal, el cambio reduce el desplazamiento de aparición por igual en cruces horizontales y verticales, manteniendo distancia al área de retorno.
- El jugador recibe 0,5 s de invulnerabilidad al cruzar; se combina con la ventana de daño de 0,8 s usando el tiempo que expire más tarde.
- El menú inicial ya no muestra título ni subtítulo. Presenta solo `START RUN` y `QUIT`; Space inicia la run y Escape sale.
- El smoke valida aparición horizontal a 15–30 px del marco, protección tras cruzar, los dos botones y el mapeo de Space/Escape. Sigue pendiente comprobar visualmente el espacio de seguridad y el menú en una partida normal.
- El atajo del menú marca el evento como atendido antes de cambiar de escena o cerrar el juego, evitando consultar el viewport después de que el menú salga del árbol.
- `git diff --check` — sin errores de whitespace; permanecen avisos de normalización LF/CRLF en recursos modificados.
- Ningún paso visual ha sido validado en ventana. Revisar tamaño/legibilidad de HUD y menús, menú de pausa durante juego, carga del volumen, reinicio con Space después de morir y transición completa de planta a planta.

## Hito incremental: moneda persistente, muerte y progresión permanente

**Estado: núcleo implementado y validado con smoke en Godot 4.8 headless; validación visual pendiente.**

### Cambios

- `Global.drops` se conserva como saldo normal único. Una instalación nueva recibe 8 monedas; drops, compras de tienda y talentos usan ese saldo. Los drops corrientes valen 1, los infectados 2; enemigos normales ahora suman 1 moneda base a su pickup (2 mínimo, 3–4 los resistentes), y los jefes dejan 10 antes de bonos de objetos/talentos. Los costes de talentos bajan entre 25–50% según nodo y profundidad para que dos plantas rindan varias mejoras.
- `Global` guarda saldo, Boss Essences, talentos, logros, desbloqueos, ascensiones y estadísticas históricas con `ConfigFile`. Los eventos existentes de muertes, recogidas, compras, pisos y jefes mantienen estas cifras.
- Al morir, `Player` retira sus objetos pasivos temporales; `DeathScreen` abre un árbol a pantalla completa. Solo se ve el nodo raíz al principio; cada compra revela sus hijas, con conectores, estados de compra y tooltip. Abajo quedan botones pequeños para ascender, jugar otra vez o salir; no se incluye resumen de estadísticas.
- Un jefe concede una Boss Essence y desbloquea el talento de nivel superior de vida. La rama consume Essences separadas del saldo normal.
- El mapa radial usa posiciones y requisitos separados en `system/talent_map_layout.gd`, mientras `Global` conserva costes, niveles, moneda, requisitos y guardado. `ui/talent_map_canvas.gd` dibuja conexiones detrás de nodos, descubre ramas según compras, permite arrastrar/zoom y ofrece recentrado y vista general. `DeathScreen` muestra el detalle y la compra del nodo seleccionado, incluidos efectos actuales/siguientes y requisitos.
- Ascensión se habilita tras alcanzar piso 4 y derrotar un jefe en la misma run. Reinicia talentos una vez en esa run, conserva monedas, Essences, logros y desbloqueos, y concede puntos según la profundidad. Los puntos pueden comprarse como daño permanente.
- Se conserva la tienda e inventario temporales existentes. Al reiniciar la escena tras morir desaparecen los objetos/effects de la run; el jugador aplica los bonos permanentes sobre su recurso base una vez.
- No se añadieron clases de especialización mutuamente excluyentes ni una expansión de pools de objetos. La rama Essence y el talento de proyectil desbloquean opciones funcionales; ampliar especializaciones queda pendiente.

### Comprobaciones

- Godot 4.8 estable, editor/importación en copia temporal del proyecto — registro de clases e importación completados. Godot notificó limitaciones del entorno al crear `user://` y leer certificados.
- `tests/demo_economy_smoke_test.tscn` — `demo_economy_smoke_test: PASS`. Añade comprobaciones de saldo tras reset, compra y efecto de talentos, vida completa, limpieza de objetos en muerte sin emitir muerte duplicada, recompensa física de monedas de jefe, desbloqueo por jefe, Essence, logros, ascensión de una sola vez, mapa radial, compra multinivel y requisitos híbridos.
- Escena principal en headless — exit code 0, sin errores de script.
- Comprobación en un proceso nuevo del archivo de guardado de prueba — `progression_reload_check: PASS` para monedas, ascensiones, logro y desbloqueo.
- Para aislar los datos reales, la copia de prueba escribió el guardado en un archivo del proyecto. No se pudo comprobar el destino de producción `user://infect_progression.cfg` dentro de esta sesión porque el entorno bloquea crear la carpeta de usuario. También se mantienen avisos del entorno Steam de logs/certificados, advertencias de navegación 2D y recursos retenidos al salir.
- El smoke no sustituye la prueba manual: falta validar la escala del panel de muerte y jugar varias runs en ventana.

## Hito: expansión del mapa y pools por capítulo

**Estado: implementado; smoke headless en Godot 4.8 PASS.**

- El mapa pasa a 40 talentos: las mejoras nuevas reutilizan estadísticas y campos reales de `AttackData` para alcance, suerte, velocidad, infección, perforación, homing, rebotes, fragmentos, crítico, explosión y Proptosis. Hay nodos híbridos que enlazan dos o tres ramas. Los talentos compuestos agregan varias estadísticas con el mismo guardado por ID.
- La rama de Esencias incluye compras de 4, 5, 6 y 8 Esencias. `Double Vision` cuesta 8 y agrega una lágrima asociada a cada trayectoria; Crown of Spores cuesta 6 e incluye daño y un proyectil extra.
- `FloorConfiguration` define pools de escenas por capítulo. `WorldDungeonRandom` agrupa pisos 1/2, 3/4, 5/6 y 7+, elige el enemigo de salas desde el pool de ese capítulo y sortea el jefe dentro de su pool.
- Se incorporaron Hopper, Charger y Mulligan al fallback. Mulligan genera un Pooter al morir; Splitter es un nuevo enemigo que deja dos Nerds al morir. Se añadieron Spore Mother y Ring Warden a los pools; Ring Warden alterna abanicos dirigidos con una descarga circular de ocho proyectiles.
- Los enemigos de tiers altos se introducen a partir del capítulo dos y la dificultad sigue elevando vida/velocidad en cada profundidad. Se revisó además el enlace del grafo para conectar habitaciones adyacentes independientemente de su orientación.
- El smoke valida agregación de AttackData, descuento persistente, escenas nuevas, ataques del Ring Warden, pools por parejas de pisos y jefes seleccionados desde los pools.
- La inspiración para las pools por capítulo y la diversidad de roles de enemigos se contrastó con la [estructura de pools de jefes](https://bindingofisaacrebirth.wiki.gg/wiki/Boss) y el [bestario de enemigos](https://bindingofisaacrebirth.wiki.gg/wiki/Enemy) de Isaac. No se descargaron assets externos; los nuevos recursos usan texturas existentes del proyecto.

## Hito: roster táctico ampliado

- El fallback registra **21 enemigos**. Se añadieron diez arquetipos configurables sobre `EnemyBase`: Gaper (embestida), Spitter (mantiene distancia y dispara abanicos), Strafing Globin (orbita y dispara), Leaper (salto de carga), Burrower (se oculta y reaparece), Nester (genera Pooters), Bomber (abanico ancho), Retaliator (contraataque), Swarmer (acoso veloz) y Shieldling (órbita defensiva).
- Se añadieron ocho jefes con patrones diferenciados: Monstro (abanico/radial), Dingle (carga y anillo), Duke of Flies (invoca esbirros), Gurdy (torretas con alternancia de patrones), Pin (se oculta y emerge cerca), Loki (cruz giratoria y tiro dirigido), Gemini (órbita y ráfaga) y Fistula (se divide al morir).
- Las pools por capítulo quedan en **10–18 enemigos** y **4–6 jefes** según el tramo de dos pisos; los arquetipos más agresivos se concentran en los pisos posteriores.
- Se reutilizan sprites y balas que ya están en el proyecto; las diferencias de color y los patrones hacen legible cada rol. Referencias de diseño: [lista y pools de jefes](https://bindingofisaacrebirth.wiki.gg/wiki/Boss) y [bestario de enemigos](https://bindingofisaacrebirth.wiki.gg/wiki/Enemy).

## Hito: segunda expansión de combate

- El fallback crece de 21 a **33 enemigos**. Doce nuevos patrones: Mimic/emboscada, Healer/curación de aliados, Blinker/teletransporte, Ghost/fases de intangibilidad, Flanker/entrada por el costado, Volleyer/ráfaga escalonada, Bouncer/rebotes, Leech/acoso que rompe distancia, Mine Layer/disparo lento de zona, Exploder/ráfaga al acercarse, Caster/abanico alterno y Berserker/aceleración al perder vida.
- Se añaden **ocho jefes**: Widow invocadora, Haunt que se oculta y reaparece, Gurglings de carga y ráfaga, Wormwood de enterrado y anillo, Rainmaker orbital con abanico, Bloat con cruces cardinales, Chub con embestida y Vis de gran abanico.
- Las pools por capítulo pasan a 10, 20, 24 y 29 enemigos; sus pools de jefe tienen 5, 10, 9 y 10 opciones. Los contenidos tardíos combinan los patrones más agresivos.
- Los patrones toman motivos de enemigos y jefes de *Isaac: Repentance+* y usan sprites y proyectiles locales del proyecto. No se descargaron assets.

### Ajuste de progresión temprana

- El primer capítulo (pisos 1–2) conserva una pool de diez enemigos de lectura directa y cinco jefes: Rapper, Spore Mother, Monstro, Dingle y Gurglings. Mimic, Leech, Bouncer, Volleyer y Haunt pasan al capítulo siguiente o posterior.
- El capítulo de pisos 3–4 queda con veinte enemigos y diez opciones de jefe; la selección de enemigos invisibles, emboscadores y patrones de presión fuerte empieza después de los dos pisos iniciales.
