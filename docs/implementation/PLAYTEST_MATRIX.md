# Prueba manual actual de Infect

Esta lista cubre la build normal que abre `ui/main_menu.tscn` y arranca `world/world_dungeon_random.tscn`. Ningún paso cuenta como validado hasta realizarlo en una ventana de Godot. Las auditorías y listas históricas se conservan en [`docs/archive/PLAYTEST_MATRIX_LEGACY.md`](../archive/PLAYTEST_MATRIX_LEGACY.md).

## Inicio, controles y daño

1. Abrir el título, iniciar partida y confirmar sala inicial, 3/3 de salud, 8 ADN y HUD visible.
2. Mover y disparar direccionalmente; confirmar cuatro tiros normales y ocho con 20/20. Mantener Space y comprobar que la mecánica probabilística no se convierte en disparo repetido accidental.
3. Recibir daño una vez y luego permanecer cerca de una fuente de daño: los corazones deben reflejar cada golpe aceptado y la protección de 0,8 s debe evitar golpes repetidos durante el parpadeo. Confirmar que después se puede volver a recibir daño.
4. Probar curación de recogidas con salud incompleta y completa. El valor extra debe sumar ADN y cada muerte debe dejar una sola recogida.

## Combate e infección

5. Matar un Globin: debe aparecer un Nerd en su posición y la sala debe seguir cerrada hasta matar también al Nerd. Comprobar que el enemigo recién aparecido no muere instantáneamente y que la protección inicial termina.
6. Disparar suficiente para observar lágrimas verdes; comprobar que dañan e infectan. Revisar infección, movimiento y feedback de los siete enemigos normales.
7. Probar hierba: las lágrimas enemigas chocan, las del jugador la destruyen y luego deja de bloquear el paso.
8. Probar los ataques especiales y sus colisiones: returning blade, remote orb, orbit, expanding ring y lob burst. Confirmar que su arte y escala se entienden en movimiento.

## Items y economía

9. Comprar en los tres puestos: inspeccionar oferta/efecto/precio, saldo insuficiente, cambio de oferta e incremento solo del puesto comprado. Verificar descuento Steam Sale, cupón único y renovación de planta.
10. Probar Blood Clot, Roid Rage, Screw, Cat-O-Nine-Tails, Growth Hormones, Green Bounty, Patient Zero, Contagious Shot, Steam Sale, Lab Coupon, Cricket's Body, Spoon Bender, Rubber Cement, 20/20, Soy Milk, Proptosis y Lord of the Pit. Revisar las combinaciones principales sin superar cuatro trayectorias base salvo 20/20.
11. Confirmar que los iconos adquiridos se muestran en columnas dentro de pantalla, que el orden crece hacia el centro y que los tooltips identifican cada objeto. Retirar/cambiar jugador en el flujo de reinicio y comprobar que no quedan iconos de inventario viejo.

## HUD y salas

12. Explorar una planta y comparar minimapa con la topología real: debe mostrar la habitación actual y sus vecinas, revelar cada nueva rama al visitarla y conservar las salas visitadas sin enseñar las zonas desconocidas. Confirmar que las posiciones y conexiones no forman siempre una línea.
13. En una sala de combate, verificar que todas las puertas conectadas están cerradas durante el encuentro y se abren al despejarla; las salidas sin habitación deben permanecer cerradas. Comprobar al menos una sala con varias salidas.
14. En cada sala de jefe, confirmar nombre y barra; recibir daño y verificar que la barra baja, y que desaparece al salir/matar al jefe.
15. Confirmar el ciclo Rapper → Charger → Summoner → Baby Plum, las trampillas, la conservación de build/ADN y la renovación de tienda. Seguir después del piso 4 y comprobar que la dificultad sigue subiendo mientras plantillas/jefes repiten.
16. Enemigos/proyectiles de salas anteriores no deben seguir actuando ni hacer daño tras una transición.

## Pausa, muerte y reinicio

17. `Esc` abre pausa sin continuar simulación; `Esc` y CONTINUE reanudan. RESTART limpia el run y vuelve a la primera planta. La barra Master Volume debe silenciar/subir/bajar el audio.
18. En pausa, MAIN MENU vuelve al título; START RUN inicia una partida limpia.
19. Morir: el juego queda pausado, Espacio reinicia directamente y los botones RESTART/MAIN MENU siguen operativos. ESC no debe reanudar la partida mientras aparece la pantalla de muerte.

## Estado

- **Headless:** el smoke `tests/demo_economy_smoke_test.tscn` verifica lógica seleccionada, no input real ni presentación.
- **Visual/manual:** todos los pasos anteriores están pendientes hasta ejecutarlos en la ventana.
