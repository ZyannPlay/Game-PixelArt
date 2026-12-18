# Combate etapa 1: pisos, hordas, jefe y habilidades Auto/Manual

## Intención
Que el modo mini muestre peleas automáticas con buenas animaciones y que el juego
nunca se pare: el jugador puede dejarlo solo en una esquina de la pantalla o intervenir.
Base para las etapas 2 (clases y grupo de 3) y 3 (inventario y equipo por clase).

## Reglas acordadas con Zyann
- Mapas con pisos (Bosque: 10). Cada piso: varias hordas y un jefe al final.
- Al perder: baja 1 piso, y otro por cada derrota más, hasta uno que complete solo.
- Al completar un piso: sube al siguiente (Ascenso, activado por defecto) o lo repite.
- Ascenso y Descenso se activan o desactivan desde un menú desplegable "Pisos".
- Habilidades en modo Auto (las gestiona el juego) o Manual (el jugador elige cuándo).
- Todo por etapas, pulido al detalle.

## Decisiones propias (marcadas como suposiciones)
- Tras perder en el piso N, el auto-subir se detiene en N-1 hasta subir de nivel.
- El héroe es un Luchador con 2 habilidades: Golpe triple y Segundo aliento (cura).
- Pelea en tiempo real por turnos de ritmo: el héroe y el primer enemigo de la fila se
  golpean; el resto espera y se acerca cuando cae el primero.
- Fuera de combate el héroe recupera un 3 % de vida por segundo; al empezar un piso, toda.

## Enfoques considerados
1. **Fichas de datos (.tres) + director de combate + componentes** (elegido): clases,
   habilidades, enemigos y mapas son recursos editables; añadir clases o un grupo de 3 en
   la etapa 2 es añadir fichas y generalizar al director, sin rehacer animaciones.
2. Todo en un script por enemigo/héroe: más rápido hoy, pero la etapa 2 obligaría a reescribir.
3. Combate por turnos con menú: no encaja con un juego que se ve en una ventana pequeña.
