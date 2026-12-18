# Naruto Storm · Mundo abierto en Godot 4

**[Jugar la Beta 04](https://thewason3.github.io/naruto-storm-open-world/) · [Código de desarrollo](https://github.com/thewason3/naruto-storm-open-world/tree/konoha-beta-1) · [Descargar proyecto ZIP](https://github.com/thewason3/naruto-storm-open-world/archive/refs/heads/konoha-beta-1.zip) · [Controles](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/docs/CONTROLES.md)**

Juego 3D para un jugador, pensado para explorar Konoha, grabar videos y crear retos personalizados en PC. La referencia de combate es la agilidad de Ultimate Ninja Storm. La versión web sirve para probar cada entrega.

> **Para continuar el desarrollo, parte de `konoha-beta-1`.** A fecha de la Beta 04, `main` contiene la primera beta. La rama `gh-pages` contiene la exportación web. Edita el proyecto Godot en la rama de desarrollo y conserva los GLB originales.

![Vista desde las pasarelas de Konoha](https://raw.githubusercontent.com/thewason3/naruto-storm-open-world/konoha-beta-1/docs/tejados04.png)

## Probar el juego en dos minutos

1. Haz clic en la ventana del juego. Muévete con **WASD**, gira con **Q / E** o el ratón y ajusta el zoom con la rueda.
2. Pulsa **F** junto a Kakashi, cruza los tres aros y derrota a Sasuke. Encadena golpes con **J**, lanza Rasengan con **K**, esquiva con **X** y mantén **C** para recargar chakra.
3. Mantén **Shift + W** contra la pared lateral de una entrada para subir al tejado. Pulsa **Espacio** dos veces para saltar y dar una voltereta.
4. **M** abre el mapa, **N** adelanta medio ciclo de luz, **H** oculta la interfaz para grabar y **R** reinicia el reto.

[Mapa](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/docs/mapa04.png) · [Interior de Ichiraku](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/docs/ichiraku04.png) · [Posturas de Naruto](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/docs/posturas.png) · [Documento de diseño](docs/GDD_NARUTO_STORM_OPEN_WORLD.md)

## Estado de la Beta 04

- **Movimiento.** Naruto tiene animaciones propias, rostro neutro, cámara orbital, doble salto, carrera por paredes y troncos, y desplazamiento con chakra por el agua.
- **Aldea.** Hay 59 edificios con planta baja accesible, 44 pasarelas entre tejados, cinco puentes sobre el río, mapa y ciclo de luz de 12 minutos. El relieve del GLB sirve de fondo. Las plantas superiores siguen cerradas.
- **Combate.** Hay una misión cronometrada, un rival con persecución y ataque anunciado, combo de tres golpes, Rasengan y esquiva. La mejor marca dura la sesión. Kakashi y Sasuke aún necesitan animaciones propias.
- **Interfaz.** Vida, chakra, objetivo, iconos con teclas, costes y tiempos de recuperación. El juego se controla con teclado y ratón.

Referencias para comparar cambios en GitHub: [código Beta 04](https://github.com/thewason3/naruto-storm-open-world/commit/b006e1f) y [exportación publicada](https://github.com/thewason3/naruto-storm-open-world/commit/55ce855).

## Plan por fases

| Fase | Entrega prevista | Estado y trabajo restante |
| --- | --- | --- |
| 1 · Movimiento | Beta 03 y 03.1 | Base jugable. Mantener el apoyo de pies, las transiciones y la cámara al cambiar pendientes, esquinas y aleros. |
| 2 · Konoha | Beta 04 | Base jugable. Variar fachadas y texturas, conectar plantas superiores y mejorar la cámara en interiores. |
| 3 · Combate | Beta 05 | **Siguiente prioridad.** Fijación de objetivo, impactos sincronizados, guardia, sustitución, retroceso, combos aéreos, kunais y varios rivales. |
| 4 · Jutsus | Beta 06 | Ampliar el sistema de chakra con sellos, afinidades, clones, variantes del Rasengan y transformaciones con límites. |
| 5 · Personajes | Beta 07 | Animar a Kakashi y Sasuke, añadir rutinas de NPC, maestros, aliados y jefes a partir de los modelos disponibles. |
| 6 · Misiones y progresión | Beta 08 | Rangos D a S, experiencia, ryō, inventario, entrenamiento, ascensos y guardado local. |
| 7 · Mundo | Beta 09 | Bosque de la Muerte, Valle del Fin, otras aldeas, encuentros y viajes rápidos. |
| 8 · Modo creador | Beta 10 | Cámara libre, cámara lenta, selección de personajes, aparición de enemigos, reglas personalizadas y retos guardados. |
| 9 · Acabado | Versión 1.0 | Sombreado estilo anime, sonido, efectos, menús, perfiles de rendimiento y ejecutable de Windows. Medir antes de anunciar una tasa de cuadros. |

## Primera tarea recomendada para el siguiente agente

**Beta 05.1 · Hacer que el duelo contra Sasuke sea fiable.** El método `strike()` de `game.gd` aplica daño al pulsar la tecla según la distancia. Esto permite que un ataque alcance a un rival detrás de una pared y que el daño llegue antes del contacto visual.

1. Separar inicio, instante de impacto y recuperación. Comprobar alcance, dirección y obstáculos en el instante de impacto. Aplicar daño una sola vez por golpe.
2. Añadir fijación de objetivo con una tecla libre, por ejemplo **Tab**. Conservar **Q / E** para la cámara. Liberar el objetivo al perderlo, ganar, morir o reiniciar.
3. Mantener los valores actuales durante la primera prueba para aislar regresiones. El golpe normal causa 12 de daño a menos de 2,7 m. Rasengan causa 34 a menos de 5 m y cuesta 35 de chakra. La esquiva cuesta 15.
4. Añadir una prueba de combate reproducible en `tools/`. Cubrir un blanco en alcance, otro detrás de una pared, chakra insuficiente, esquiva, victoria, derrota y reinicio. Comprobar también que el jugador pueda completar la misión desde Kakashi.

**Criterio de entrega:** el impacto coincide con la animación, una pared bloquea el daño y reiniciar deja al jugador libre de objetivos y ataques pendientes. Después se puede ampliar la defensa y el combate aéreo.

## Continuar desde el repositorio

En una copia limpia, revisa el estado antes de cambiar de rama. Si ya trabajas sobre la Beta 04 o una versión posterior, conserva los cambios locales y comprueba el historial antes de actualizar.

```bash
git status --short --branch
git fetch origin
git switch -c fase3-combate origin/konoha-beta-1
```

Usa un nombre nuevo si esa rama ya existe. Abre `project.godot` en Godot 4, espera la importación y pulsa **F5**. La Beta 04 se probó con **Godot 4.7.2** en modo de compatibilidad. Blender 4.3 y Python 3 solo hacen falta para regenerar las animaciones.

| Archivo o directorio | Responsabilidad |
| --- | --- |
| `main.tscn`, `game.gd` | Escena de inicio, movimiento, cámara, personajes, misión, combate y luz. |
| `district.gd` | Construcción de la aldea, interiores, colisiones, puentes y pasarelas. |
| `hud.gd`, `ui/` | Interfaz, mapa e iconos. Actualizar también `docs/CONTROLES.md` si cambian las teclas. |
| `assets/characters/` | Modelos de personajes. `runner.glb` es la versión animada y `neutral.png` se aplica al rostro desde Godot. |
| `assets/world/`, `assets/props/` | Escenarios y objetos aportados. Algunos GLB siguen pendientes de integración. |
| [Guía de Blender](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/tools/README.md) | Regeneración mediante `tools/motion.py` y `tools/bind.py`. Conservar la importación a 24 fps y sincronizar `CLIPS` con la línea de tiempo. |

### Pruebas y publicación

Ejecuta desde la raíz de la rama de desarrollo. Si el ejecutable se llama `godot`, sustituye `godot4` en los comandos.

```bash
godot4 --headless --import
godot4 --headless --fixed-fps 60 -s tools/check_motion.gd
godot4 --headless --fixed-fps 60 -s tools/check_village.gd
```

La primera prueba revisa la postura y la desviación del pie de apoyo. La segunda comprueba las entradas, salidas, pasarelas y cruces del río. Ambas pasaron en la Beta 04. Complementarlas con una revisión visual de perfil, desde un tejado y al entrar en Ichiraku. Las pruebas físicas por sí solas no detectan si un panel tapa la cámara.

- **Mejora técnica pendiente:** guardar un perfil de exportación web reproducible. La Beta 04 se exportó fuera del repositorio con la plantilla Web de Godot sin hilos. Falta versionar `export_presets.cfg`. Evitar rutas absolutas de una máquina concreta.
- Para publicar, probar la exportación por HTTP, mantener separados el código y los archivos generados, y comprobar que GitHub Pages indique `built` para el commit correcto de `gh-pages`.
- Trabajar en entregas pequeñas. Registrar qué se probó, las limitaciones y el siguiente paso. Conservar las versiones anteriores y evitar regenerar recursos que no cambiaron.
