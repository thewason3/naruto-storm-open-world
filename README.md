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

## Plan de desarrollo — Naruto Mundo Abierto

**Objetivo:** crear un juego 3D de mundo abierto personalizado para grabar videos, con exploración libre, combate dinámico inspirado en Storm, misiones, progresión y herramientas para crear retos.

Vamos a trabajar por fases, aprovechando los GLB aportados y evitando gastar créditos en rehacer sistemas constantemente.

**Cómo leer el plan.** Una casilla marcada indica una función implementada. Una casilla abierta con 🟡 indica trabajo parcial y explica qué falta. Las demás casillas abiertas están pendientes. En las tablas, ✅ significa hecho, 🟡 parcial y ⬜ pendiente.

**Punto de continuación: fase 3, Beta 05.1.** Empezar por [el duelo contra Sasuke](#primera-tarea-recomendada-para-el-siguiente-agente). Las fases 1 y 2 tienen entregas jugables. Sus pendientes de pulido se mantienen abiertos.

### Fase 1 — Pulir a Naruto

**Prioridad máxima**

- [ ] 🟡 Eliminar temblores, deslizamientos y movimientos bruscos. Se estabilizó el reposo y se sincronizaron las zancadas. Revisar giros rápidos, pendientes y transiciones en aleros.
- [x] Mejorar las animaciones en Blender. Se rehízo la postura de descanso con las manos a los lados, se separó la trepada de la carrera y se sincronizó la importación a 24 fps.
- [x] Carrera ninja con los brazos hacia atrás.
- [x] Transiciones naturales entre caminar, correr y detenerse. Hay aceleración, frenado y mezcla de animaciones.
- [x] Saltos, aterrizajes y acrobacias. El segundo salto incluye una voltereta.
- [ ] 🟡 Cámara cinematográfica en tercera persona. Hay giro orbital, zoom, suavizado y detección de obstáculos. Falta pulir los encuadres en espacios estrechos y al cambiar de altura.
- [ ] 🟡 Colisiones precisas con el entorno. Se probaron las rutas principales. Revisar balcones, mobiliario, esquinas y bordes de tejados.
- [x] Correr por paredes, árboles y superficies de agua mediante chakra. Se puede practicar en los troncos, el estanque y el río.

**Resultado esperado:** controlar a Naruto debe ser divertido incluso sin enemigos.

### Fase 2 — Reconstrucción de Konoha

Utilizar el GLB actual como referencia para remodelar la aldea progresivamente.

- [x] Monumento de los Hokages. Se conservó el relieve del GLB como fondo.
- [ ] 🟡 Residencia y oficina del Hokage. La torre tiene despacho accesible en la planta baja. Falta la residencia y el acceso a los pisos superiores.
- [x] Ichiraku Ramen con interior accesible, barra, taburetes y cuencos.
- [x] Academia ninja con aula y pupitres.
- [x] Hospital con camas. La atención médica queda pendiente como mecánica.
- [x] Barrio Uchiha con viviendas y sala del clan.
- [ ] 🟡 Casas habitables y comercios. Las 59 plantas bajas son accesibles. Faltan plantas superiores, más variedad de interiores y compraventa.
- [x] Puertas principales y murallas.
- [x] Campos de entrenamiento con blancos de práctica. Falta vincularlos al sistema de daño.
- [ ] 🟡 Bosques, ríos, puentes y caminos. Hay arboledas, ribera, cinco puentes y calles. Falta ampliar el bosque exterior.
- [x] Tejados transitables y rutas de parkour. Se probaron 44 pasarelas.
- [x] Iluminación, sombras, vegetación y cielo mejorados.
- [x] Ciclo de día y noche. Dura 12 minutos y **N** adelanta medio ciclo.

**Resultado esperado:** una aldea completa, coherente y explorable, con identidad visual propia.

**Mejoras pendientes:** diferenciar fachadas, cubiertas y texturas por barrio. Para añadir pisos, probar escaleras, cámaras y colisiones en un edificio antes de repetir el cambio en toda la aldea.

### Fase 3 — Sistema de combate

- [ ] Fijación de enemigos.
- [ ] 🟡 Combos terrestres y aéreos. **J** encadena dos puñetazos y una patada. Faltan lanzamientos, seguimiento y combos en el aire.
- [ ] Bloqueo y ruptura de defensa.
- [ ] Sustitución mediante troncos. Actualmente **X** ejecuta una esquiva.
- [ ] Desplazamiento rápido con chakra dirigido hacia el adversario.
- [ ] Lanzamiento de kunais y shurikens. El modelo del kunai está en `assets/props/`.
- [ ] 🟡 Golpes con impacto, retroceso y derribo. Hay daño y efectos visuales. Falta sincronizar el contacto, comprobar obstáculos y aplicar reacción física al rival.
- [ ] Combate contra varios enemigos.
- [ ] 🟡 Inteligencia artificial con diferentes dificultades. Sasuke persigue, avisa y ataca. Falta graduar dificultad, defensa y toma de decisiones.
- [ ] Cámara dinámica durante los enfrentamientos.

**Resultado esperado:** enfrentamientos fluidos, estratégicos y entretenidos para grabar.

### Fase 4 — Jutsus y reglas del universo

| Sistema | Funcionamiento previsto | Estado |
| --- | --- | --- |
| Chakra | Consumo, recuperación y agotamiento | 🟡 Hay costes, recarga con C y límites por energía disponible. Falta definir el estado de agotamiento. |
| Taijutsu | Combate físico y combos | 🟡 Combo básico disponible. Falta completar el sistema de la fase 3. |
| Ninjutsu | Técnicas especiales con coste de chakra | 🟡 Rasengan disponible. Faltan las demás técnicas y sus condiciones. |
| Genjutsu | Ilusiones y alteraciones temporales | ⬜ Pendiente |
| Sustitución | Usos limitados y recuperación | ⬜ Pendiente |
| Afinidades elementales | Ventajas y desventajas entre elementos | ⬜ Pendiente |
| Transformaciones | Poder temporal con condiciones y límites | ⬜ Pendiente |
| Sellos manuales | Animaciones y tiempos de ejecución | ⬜ Pendiente |

#### Primeras habilidades de Naruto

- [x] Rasengan. **K** consume 35 de chakra y activa la esfera en la mano. El ajuste del impacto pertenece a la fase 3.
- [ ] Clones de sombra con inteligencia artificial.
- [ ] Rasengan gigante.
- [ ] Rasenshuriken.
- [ ] Modo Sabio.
- [ ] Transformaciones progresivas de Kurama.

### Fase 5 — Personajes y NPC

Aprovecharemos los modelos ya entregados, preparando sus esqueletos, animaciones y comportamientos individuales. La disponibilidad de un GLB se registra por separado de su función jugable.

| Personaje | Función inicial | Estado |
| --- | --- | --- |
| Naruto | Protagonista jugable | ✅ Controlable y animado. Rostro neutro y textura renovada. |
| Sasuke | Rival y personaje jugable | 🟡 Rival del duelo. Faltan animaciones propias, técnicas y selección como jugador. |
| Kakashi | Maestro y entrenador | 🟡 Inicia el reto con F. Faltan animaciones, lecciones y entrenamiento. |
| Jiraiya | Maestro de técnicas avanzadas | ⬜ GLB disponible. Falta integrarlo. |
| Tsunade | Hokage y asignación de misiones | ⬜ GLB disponible. Falta integrarla. |
| Konohamaru | Compañero de entrenamiento | ⬜ GLB disponible. Falta integrarlo. |
| Itachi | Enemigo de élite | ⬜ GLB disponible. Falta integrarlo. |
| Pain | Jefe de incursión | ⬜ GLB disponible. Falta integrarlo. |
| Orochimaru | Jefe especial | ⬜ GLB disponible. Falta integrarlo. |

También incorporaremos habitantes con rutinas en la aldea.

- [ ] Aldeanos que recorran las calles.
- [ ] Comerciantes que atiendan los establecimientos.
- [ ] Guardias en las puertas y murallas.
- [ ] Ninjas que recorran la aldea.

### Fase 6 — Misiones y progresión

| Rango | Ejemplos previstos | Estado |
| --- | --- | --- |
| D | Buscar objetos, entregar paquetes, atrapar animales | 🟡 Existe «La ruta de los sellos», con tres aros, cronómetro y duelo. Faltan los tres tipos de encargo de esta fila. |
| C | Escoltas, patrullas y bandidos | ⬜ Pendiente |
| B | Rescates y enfrentamientos ninja | ⬜ Pendiente |
| A | Infiltraciones y enemigos de élite | ⬜ Pendiente |
| S | Akatsuki, invasiones y amenazas especiales | ⬜ Pendiente |

- [ ] Sistema de experiencia y niveles.
- [ ] Dinero en ryō.
- [ ] Inventario y tiendas.
- [ ] Entrenamiento con maestros.
- [ ] Exámenes de ascenso ninja.
- [ ] Reputación.
- [ ] Guardado y carga de partidas. El récord actual dura una sesión.

### Fase 7 — Expansión del mundo

- [ ] Bosque de la Muerte.
- [ ] Valle del Fin.
- [ ] Aldea de la Arena.
- [ ] Aldea de la Lluvia.
- [ ] Escondites de Akatsuki.
- [ ] Guaridas de Orochimaru.
- [ ] Encuentros aleatorios.
- [ ] Viajes rápidos entre ubicaciones.

### Fase 8 — Modo creador para tus videos ⭐

Esta será una de las características principales del juego personalizado.

- [ ] Menú de administrador.
- [ ] Generar enemigos en cualquier ubicación.
- [ ] Seleccionar personajes.
- [ ] Cambiar estadísticas, vida y chakra.
- [ ] Inmortalidad y chakra infinito.
- [ ] Desbloquear habilidades.
- [ ] Cámara libre y cinematográfica.
- [ ] Cámara lenta.
- [x] Ocultar interfaz. **H** alterna la interfaz y el marcador.
- [ ] 🟡 Cambiar clima y hora. **N** adelanta seis minutos del ciclo. Falta elegir una hora concreta y controlar el clima.
- [ ] Crear invasiones y batallas personalizadas.
- [ ] Guardar configuraciones de retos.

#### Ejemplos de videos que podrás hacer

Estos retos sirven para orientar el diseño del modo creador. Siguen pendientes como escenarios configurables.

- ¿Puede Naruto sobrevivir a 100 ninjas?
- Sobreviví 100 días en el mundo de Naruto.
- Defendí Konoha de una invasión de Akatsuki.
- Naruto sin chakra contra todos los Hokages.
- Empecé como estudiante y terminé siendo Hokage.
- ¿Qué pasaría si Pain atacara Konoha de noche?

### Fase 9 — Calidad gráfica y optimización

- [ ] 🟡 Estética anime mediante cel shading. Hay materiales estilizados. Falta unificar el sombreado por bandas del entorno y los personajes.
- [ ] 🟡 Contornos de personajes. Algunos modelos incluyen mallas de contorno. Falta uniformar su grosor y visibilidad.
- [ ] 🟡 Efectos de chakra y partículas. Se ven la esfera del Rasengan y pulsos de impacto. Falta ampliar las partículas y los efectos de carga.
- [ ] Sonidos ambientales y de combate.
- [ ] 🟡 Interfaz profesional. Hay barras de vida y chakra, seis iconos, atajos, costes, recuperación, objetivos y mapa. Falta revisar legibilidad y escalado en distintas resoluciones.
- [ ] Menú principal y configuración gráfica.
- [ ] Optimización para mantener 60 FPS en equipos compatibles. Medir en PC y navegador, en calles, interiores, tejados y combates.
- [ ] Ejecutable de Windows.
- [ ] 🟡 Versión web optimizada para pruebas rápidas. La Beta 04 está publicada. Faltan un perfil de exportación reproducible y mediciones de carga y rendimiento.

## Orden de las próximas versiones

| Versión | Objetivo | Estado |
| --- | --- | --- |
| Beta 01 | Prototipo jugable | ✅ Entregada |
| Beta 02 | Primeras animaciones y distrito central | ✅ Entregada y ampliada en versiones posteriores |
| Beta 03 | Movimiento, físicas y cámara | ✅ Entregada. La 03.1 añadió ajustes de postura, rostro y zancada. |
| Beta 04 | Reconstrucción de Konoha | 🟡 Publicada con los pendientes de la fase 2 |
| Beta 05 | Combate avanzado | 🟡 Próxima entrega. Partir del duelo existente. |
| Beta 06 | Jutsus y transformaciones | ⬜ Pendiente |
| Beta 07 | Personajes e inteligencia artificial | ⬜ Pendiente |
| Beta 08 | Misiones y progresión | ⬜ Pendiente |
| Beta 09 | Expansión del mundo | ⬜ Pendiente |
| Beta 10 | Modo creador de contenido | ⬜ Pendiente |
| 1.0 | Pulido general y lanzamiento local | ⬜ Pendiente |

## Reglas de trabajo para ahorrar créditos

1. Trabajar una fase a la vez.
2. Reutilizar modelos, esqueletos y sistemas existentes.
3. Comprobar visualmente cada cambio importante.
4. Mantener versiones anteriores recuperables.
5. Evitar añadir mecánicas sobre sistemas defectuosos.
6. Entregar una versión jugable por cada fase.
7. Priorizar la versión local para PC y utilizar GitHub Pages para pruebas rápidas.

El orden original priorizó el control de Naruto en la Beta 03 y después la reconstrucción de Konoha en la Beta 04. Al terminar cada entrega, actualizar las casillas, enlazar las pruebas y dejar la siguiente tarea concreta.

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
git fetch origin refs/heads/konoha-beta-1:refs/remotes/origin/konoha-beta-1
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
