# Game PixelArt

Juego pixel art infinito para PC, hecho con **Godot 4** (probado para 4.5). Mezcla de automático y manual: el héroe avanza solo, y el juego puede quedarse en una ventana pequeña en un costado de la pantalla mientras haces otra cosa.

## Prototipo actual: modo mini

- Ventana pequeña (480x270), **sin bordes**, **siempre encima** y anclada **abajo a la derecha** de la pantalla (respetando la barra de tareas).
- Un héroe camina solo hacia la derecha por un escenario que se **genera sin fin** (suelo, árboles, arbustos y rocas) con fondo de montañas y colinas en parallax.
- Al pasar el ratón por la ventana aparecen dos botones: **pantalla completa** y **cerrar**.
- Atajos: **F11** alterna mini / pantalla completa, **Esc** vuelve a mini.
- En modo mini, **arrastra con el clic izquierdo** para mover la ventana. Al volver de pantalla completa regresa a donde la dejaste.
- En modo mini corre a 30 FPS para gastar menos; en pantalla completa a 60.

## Combate (etapa 1)

- El mapa **Bosque** tiene **10 pisos**. Cada piso tiene varias **hordas** (3 en el piso 1, una más cada 3 pisos) y al final un **jefe**, el Rey Slime.
- El héroe (un **Luchador**) camina solo; cuando llega a una horda se para y pelean solos: golpes con espada, enemigos que saltan, embisten o se lanzan en picado, destellos, números de daño, chispas y sacudidas de pantalla.
- Al ganar recibes **oro** y **experiencia**; al subir de nivel el héroe es más fuerte.
- Menú desplegable **Pisos** (tecla **S**) con dos opciones, las dos activadas de entrada:
  - **Ascenso:** al completar un piso pasas al siguiente. Apagado, repites el mismo piso.
  - **Descenso:** al perder bajas **1 piso**, y otro más con cada derrota, hasta llegar a uno que puedas completar solo. Apagado, reintentas el mismo piso.
- El juego nunca se para: tras una derrota el héroe revive y sigue.
- **Habilidades** del Luchador: *Golpe triple* (tecla **1**) y *Segundo aliento* (cura, tecla **2**). En modo **Auto** el juego las lanza solo; en **Manual** las lanzas tú (los botones parpadean cuando están listas).
- Atajos: **A** cambia Auto/Manual, **S** abre el menú de pisos. Pasa el ratón por un botón para ver su ayuda.
- La partida se guarda sola en `user://progreso.cfg`.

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
| `scripts/progreso.gd` | Autoload `Progreso`: piso, nivel, oro, opciones y las reglas de subir/bajar de piso. Guarda la partida. |
| `scripts/combate/director.gd` | Nodo `Combate`: pisos, hordas, jefe, peleas y habilidades (Auto/Manual). |
| `scripts/combate/combatiente*.gd`, `enemigo.gd` | Quien pelea: vida, ritmo de golpes y todas las animaciones de combate. |
| `scripts/combate/efectos.gd` | Números de daño, chispas y cortes. |
| `scripts/interfaz/hud_combate.gd` | Interfaz del combate (piso, hordas, jefe, botones, oro y nivel, anuncios). |
| `scripts/interfaz/texto_pixel.gd` | Fuente pixel 3x5 propia, nítida a cualquier escala. |
| `scripts/datos/` | Tipos de ficha: `DatosClase`, `DatosHabilidad`, `DatosEnemigo`, `DatosMapa`. |
| `datos/` | Las fichas (`.tres`): Luchador, habilidades, enemigos y el mapa Bosque. Se editan en el inspector de Godot para equilibrar el juego sin tocar código. |
| `herramientas/simular.gd` | Simula partidas largas sin ventana para revisar el equilibrio. |
| `assets/` | Sprites de marcador de posición (originales, para reemplazar). |
| `herramientas/generar_sprites.py` | Regenera los sprites de `assets/` (requiere Python y Pillow). |

Resolución interna: **240x135** píxeles, escalada sin suavizado (en mini x2, en 1080p x8). Baldosas de 16x16 y el suelo está en y = 96.

## Suposiciones de este prototipo

Estas decisiones se tomaron sin preguntar y son fáciles de cambiar:

- **Godot 4.5** con el renderizador *Compatibility* (más ligero y compatible con más PCs).
- **Ventana mini de 480x270 abajo a la derecha** (`TAMANO_MINI` y `ESQUINA` en `scripts/ventana.gd`).
- El héroe camina **siempre hacia la derecha** a 28 px/s.
- Combate: si pierdes en el piso N con **Ascenso** y **Descenso** activados, el ascenso se queda en N-1 hasta que subas de nivel (para no subir y caer sin parar).
- Escenario **plano** por ahora; la generación usa una semilla fija para que sea reproducible.
- Textos y nombres del código **en español**.

## Siguientes pasos posibles

- Etapa 2: clases (Luchador, Mago, Sacerdote, Asesino...) y grupo de hasta 3 personajes en combate.
- Etapa 3: inventario y equipo, con objetos limitados por clase.
- Guardar la posición de la ventana entre sesiones.
- Reubicar el mundo cada cierto tiempo para que las coordenadas no crezcan sin límite en partidas muy largas.
