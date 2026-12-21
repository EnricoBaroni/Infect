# Infect

Infect es un roguelike de acción cenital inspirado en *The Binding of Isaac*. La demo actual combina combate rápido, objetos que modifican la build y una economía de infección con ADN.

## Bucle de la demo

La partida comienza en el menú. Al iniciar, el jugador entra en la sala de preparación, atraviesa cuatro salas de combate, lucha contra el jefe y usa una trampilla para avanzar. Los cuatro conjuntos de habitaciones y jefes se repiten en un ciclo endless; la dificultad sigue subiendo.

El jugador empieza con 3 de salud, 8 ADN y una salva base de cuatro proyectiles. Cada proyectil puede infectar con una probabilidad base del 5 %, modificada por suerte. El proyectil infectado conserva su daño y añade infección. Un enemigo normal deja una recogida de valor 1; uno infectado, de valor 2. La recogida cura un punto si falta salud y convierte el valor sobrante en ADN.

La tienda tiene tres puestos: Adaptaciones, Economía/Infección y Mutaciones de ataque. Sus precios empiezan en 3, 5 y 8 ADN. La lista activa contiene 17 objetos; el catálogo está en [ITEM_CATALOG.md](docs/implementation/ITEM_CATALOG.md).

## Controles y HUD

- Movimiento y disparo direccional según las acciones configuradas en `project.godot`.
- `Esc`: abre o cierra la pausa; la pausa ofrece continuar, reiniciar, volver al menú y cambiar el volumen maestro.
- Tras morir, `Espacio` reinicia la partida; también hay botones de reinicio y menú.
- El HUD muestra salud, estadísticas, objetos adquiridos, planta, minimapa y barra de salud durante un combate de jefe.

## Documentación vigente

- [Plan y comprobaciones de la demo](docs/implementation/DEMO_PLAN.md): alcance implementado y validación pendiente.
- [Contexto técnico actual](docs/implementation/AGENT_CONTEXT.md): estado, contratos de sistemas y límites.
- [Trabajo pendiente y mejoras](docs/implementation/backlog.md): prioridades actuales y propuestas posteriores.
- [Pruebas manuales](docs/implementation/PLAYTEST_MATRIX.md): lista vigente para Godot.
- [Catálogo de objetos](docs/implementation/ITEM_CATALOG.md) y [CSV](docs/implementation/ITEM_CATALOG.csv).

Los documentos de prototipo, las auditorías y los roadmaps anteriores se conservan en [docs/archive](docs/archive/README.md). Si contradicen el código o el plan de demo, se consideran históricos.
