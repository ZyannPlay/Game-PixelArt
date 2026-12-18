# Game PixelArt

Juego pixel art infinito para PC, hecho con **Godot 4** (probado para 4.5). Mezcla de automático y manual: el héroe avanza solo, y el juego puede quedarse en una ventana pequeña en un costado de la pantalla mientras haces otra cosa.

## Prototipo actual: modo mini

- Ventana pequeña (480x270), **sin bordes**, **siempre encima** y anclada **abajo a la derecha** de la pantalla (respetando la barra de tareas).
- Un héroe camina solo hacia la derecha por un escenario que se **genera sin fin** (suelo, árboles, arbustos y rocas) con fondo de montañas y colinas en parallax.
- Al pasar el ratón por la ventana aparecen dos botones: **pantalla completa** y **cerrar**.
- Atajos: **F11** alterna mini / pantalla completa, **Esc** vuelve a mini.
- En modo mini, **arrastra con el clic izquierdo** para mover la ventana. Al volver de pantalla completa regresa a donde la dejaste.
- En modo mini corre a 30 FPS para gastar menos; en pantalla completa a 60.

## Cómo abrirlo

1. Instala [Godot 4.5 o más nuevo](https://godotengine.org/download) (versión estándar, no hace falta la .NET).
2. En el gestor de proyectos: **Importar** → elige `project.godot` de esta carpeta.
3. Pulsa **F5**.

> Importante: desde Godot 4.4 el editor puede ejecutar el juego **incrustado** en la pestaña "Game", y ahí no se ve la ventana mini real. Para probarla, en la pestaña **Game** desactiva "Embed Game on Next Play" (o exporta el juego).

## Estructura

| Ruta | Qué es |
|---|---|
| `escenas/main.tscn` | Escena principal: fondo, suelo, decoración, héroe, cámara y botones. |
| `scripts/ventana.gd` | Autoload `Ventana`: modos mini / completo, anclaje a la esquina, arrastre y atajos. Emite `modo_cambiado(es_mini)`. |
| `scripts/mundo.gd` | Genera y borra el escenario por trozos de 256 px según avanza el héroe. `semilla` fija el mundo. |
| `scripts/heroe.gd` | Movimiento automático. `velocidad` (px/s) y `caminando` (ponlo en `false` para detenerlo; emite `se_detuvo` / `reanudo`). |
| `scripts/botones_ventana.gd` | Botones de la esquina y su aparición al pasar el ratón. |
| `assets/` | Sprites de marcador de posición (originales, para reemplazar). |
| `herramientas/generar_sprites.py` | Regenera los sprites de `assets/` (requiere Python y Pillow). |

Resolución interna: **240x135** píxeles, escalada sin suavizado (en mini x2, en 1080p x8). Baldosas de 16x16 y el suelo está en y = 96.

## Suposiciones de este prototipo

Estas decisiones se tomaron sin preguntar y son fáciles de cambiar:

- **Godot 4.5** con el renderizador *Compatibility* (más ligero y compatible con más PCs).
- **Ventana mini de 480x270 abajo a la derecha** (`TAMANO_MINI` y `ESQUINA` en `scripts/ventana.gd`).
- El héroe camina **siempre hacia la derecha** a 28 px/s; aún no hay controles manuales ni combate.
- Escenario **plano** por ahora; la generación usa una semilla fija para que sea reproducible.
- Textos y nombres del código **en español**.

## Siguientes pasos posibles

- Combate con animación cuando aparece un enemigo.
- Partes manuales (mejoras, elegir camino, habilidades).
- Guardar progreso y la posición de la ventana entre sesiones.
- Reubicar el mundo cada cierto tiempo para que las coordenadas no crezcan sin límite en partidas muy largas.
