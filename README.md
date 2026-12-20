# Naruto Storm · Mundo abierto en Godot 4

**[Jugar la Beta 06.3](https://thewason3.github.io/naruto-storm-open-world/?v=063) · [Código de desarrollo](https://github.com/thewason3/naruto-storm-open-world/tree/konoha-beta-1) · [Descargar proyecto ZIP](https://github.com/thewason3/naruto-storm-open-world/archive/refs/heads/konoha-beta-1.zip) · [Controles](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/docs/CONTROLES.md)**

Juego 3D para un jugador, pensado para explorar Konoha, grabar videos y crear retos personalizados en PC. La referencia de combate es la agilidad de Ultimate Ninja Storm. La versión web sirve para probar cada entrega.

> **Para continuar el desarrollo, parte de `konoha-beta-1`.** A fecha de la Beta 05, `main` contiene la primera beta. La rama `gh-pages` contiene la exportación web. Edita el proyecto Godot en la rama de desarrollo y conserva los GLB originales.

![Vista desde las pasarelas de Konoha](https://raw.githubusercontent.com/thewason3/naruto-storm-open-world/konoha-beta-1/docs/tejados04.png)

## Probar el juego en dos minutos

**Pulsa B para practicar contra Sasuke** desde la aldea o la pantalla de resultado. Puedes repetir el duelo sin hacer la ruta y sin modificar tu récord. [Ver una pelea de prueba](https://thewason3.github.io/naruto-storm-open-world/duelo063.mp4).

Los jutsus están disponibles para probar sin requisito de rango. Usa **7** para invocar dos clones, **8** para el Rasengan gigante y **9** para el Rasenshuriken. Puedes hacer clic en sus iconos durante el combate. Mantén **C** para recuperar chakra. El Katon de Sasuke fija su dirección al comenzar los sellos. Muévete de lado o interrúmpelo. Bloquea con **V** justo antes del impacto para recuperar chakra y abrir una oportunidad de contraataque.

1. Haz clic en la ventana del juego. Muévete con **WASD**, gira con **Q / E** o el ratón y ajusta el zoom con la rueda.
2. Pulsa **F** junto a Kakashi, cruza los tres aros y enfrenta a Sasuke. Selecciona objetivo con **Tab** o haciendo clic sobre el rival (**Esc** libera el objetivo). Usa **1–6** junto a **WASD** (**1 / Clic Izq.** Combo, **2** Lanzar/Aéreo, **3** Rasengan, **4** Kunai/Shuriken, **5** Impulso Chakra, **6** Sustitución con tronco), **Clic Der.** para bloquear, **X** esquivar y **C** cargar chakra (los atajos clásicos **J / K / L / I / U / V / Z** también siguen activos).
3. Cambia la dificultad de la IA con **F1 / F2 / F3** (o clic en el HUD) y alterna combate **1v1 / 1v3** con **G**.
4. Mantén **Shift + W** contra la pared lateral de una entrada para subir al tejado. Pulsa **Espacio** dos veces para saltar y dar una voltereta. **M** abre el mapa, **N** adelanta medio ciclo de luz, **H** oculta la interfaz para grabar y **R** reinicia el reto.

[Combate Beta 05](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/docs/combate05.png) · [Mapa](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/docs/mapa04.png) · [Interior de Ichiraku](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/docs/ichiraku04.png) · [Posturas de Naruto](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/docs/posturas.png) · [Documento de diseño](docs/GDD_NARUTO_STORM_OPEN_WORLD.md)

## Estado de la Beta 05 (Fase 3 · Combate completada)

- **Movimiento.** Naruto conserva sus animaciones propias, rostro neutro, cámara orbital, doble salto, carrera por paredes y troncos, y desplazamiento con chakra por el agua; se añadieron animaciones de bloqueo, lanzamiento, golpe aéreo, lanzamiento de kunai y recuperación tras caída.
- **Aldea.** Hay 59 edificios con planta baja accesible, 44 pasarelas entre tejados, cinco puentes sobre el río, mapa y ciclo de luz de 12 minutos. El relieve del GLB sirve de fondo. Las plantas superiores siguen cerradas.
- **Combate (Fase 3 completa).** Selección de objetivo estilo RPG (**Tab** o clic directo sobre el enemigo) + mira central, cámara dinámica, daño sincronizado a los fotogramas de impacto, bloqueo por paredes, animaciones esqueléticas propias de Sasuke hechas en Blender (`sasuke_anim.glb`), combos terrestres y aéreos (**1 / Clic Izq.**), lanzamiento y persecución aérea (**2**), Rasengan (**3**), kunais/shurikens 3D a escala real dirigidos al objetivo o mira (**4**), Chakra Dash (**5**), sustitución con 4 troncos (**6**), bloqueo y ruptura (**Clic Der.**), esquiva direccional (**X**), IA con 3 dificultades (**F1–F3**) y modo multi-enemigo **1v3** (**G**), partículas, sacudida de cámara y efectos sonoros originales.
- **Interfaz.** Vida, chakra, barra de defensa, 4 indicadores de troncos, marco superior de objetivo seleccionado (estilo WoW/Albion), barras flotantes 3D de enemigos, dificultad de IA y barra RPG de 10 habilidades clicables con el ratón.

Referencias anteriores: [código Beta 04](https://github.com/thewason3/naruto-storm-open-world/commit/b006e1f) y [exportación Beta 04](https://github.com/thewason3/naruto-storm-open-world/commit/55ce855).

## Plan de desarrollo — Naruto Mundo Abierto

**Objetivo:** crear un juego 3D de mundo abierto personalizado para grabar videos, con exploración libre, combate dinámico inspirado en Storm, misiones, progresión y herramientas para crear retos.

Vamos a trabajar por fases, aprovechando los GLB aportados y evitando gastar créditos en rehacer sistemas constantemente.

**Cómo leer el plan.** Una casilla marcada indica una función implementada. Una casilla abierta con 🟡 indica trabajo parcial y explica qué falta. Las demás casillas abiertas están pendientes. En las tablas, ✅ significa hecho, 🟡 parcial y ⬜ pendiente.

**Punto de continuación: fase 4, Beta 06.** La fase 3 (Betas 05.1 a 05.4) quedó completada y validada con `check_motion.gd`, `check_village.gd` y `check_combat.gd`. Las fases 1 y 2 conservan sus pendientes de pulido abiertos.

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

- [x] Fijación de enemigos (**Tab** fija, cambia y libera objetivo con aro visual 3D).
- [x] Combos terrestres y aéreos (**J** encadena combos en suelo y aire; **L** lanza al aire y ejecuta persecución aérea).
- [x] Bloqueo y ruptura de defensa (**V / Clic derecho** con escudo de chakra, barra de defensa y ruptura con aturdimiento).
- [x] Sustitución mediante troncos (**Z** usa hasta 4 troncos recargables con humo y teletransporte detrás del atacante; **X** mantiene la esquiva direccional).
- [x] Desplazamiento rápido con chakra dirigido hacia el adversario (**U**, Chakra Dash con cancelación de combos).
- [x] Lanzamiento de kunais y shurikens (**I** alterna `kunai_naruto.glb` y shuriken giratorio con colisión contra paredes).
- [x] Golpes con impacto, retroceso y derribo (daño sincronizado con la animación, comprobación de obstáculos, reacciones físicas y recuperación con **Espacio**).
- [x] Combate contra varios enemigos (**G** alterna duelo 1v1 y combate coordinado 1v3).
- [x] Inteligencia artificial con diferentes dificultades (**1** Genin, **2** Chunin, **3** Jonin; gestiona chakra, bloqueo, esquiva, sustitución y rodeo de edificios).
- [x] Cámara dinámica durante los enfrentamientos (encuadre dinámico al fijar objetivo, transición fluida y sacudida en golpes fuertes).

**Resultado esperado:** enfrentamientos fluidos, estratégicos y entretenidos para grabar.

### Fase 4 — Jutsus y reglas del universo

| Sistema | Funcionamiento previsto | Estado |
| --- | --- | --- |
| Chakra | Consumo, recuperación y agotamiento | ✅ Al llegar a cero se bloquean el impulso y los proyectiles hasta recuperar 15 puntos. Mantén C para recargar. |
| Taijutsu | Combate físico y combos | ✅ Combos terrestres, aéreos, lanzamiento, persecución aérea, derribo y recuperación implementados en la fase 3. |
| Ninjutsu | Técnicas especiales con coste de chakra | 🟡 Rasengan, clones, Rasengan gigante y Rasenshuriken disponibles. Aprendizaje por rango pendiente. |
| Genjutsu | Ilusiones y alteraciones temporales | ⬜ Pendiente |
| Sustitución | Usos limitados y recuperación | ✅ 4 troncos recargables con Kawarimi implementados en la fase 3 (**Z**). |
| Afinidades elementales | Ventajas y desventajas entre elementos | ⬜ Pendiente |
| Transformaciones | Poder temporal con condiciones y límites | ⬜ Pendiente |
| Sellos manuales | Animaciones y tiempos de ejecución | 🟡 La recarga empieza tras 0,42 s de sellos. Quedan las secuencias específicas de cada técnica. |

#### Primeras habilidades de Naruto

- [x] Rasengan. **K** consume 35 de chakra, activa la esfera en la mano y aplica impacto sincronizado con derribo y bloqueo por paredes.
- [x] Clones de sombra con inteligencia artificial.
- [x] Rasengan gigante.
- [x] Rasenshuriken.
- [ ] Modo Sabio.
- [ ] Transformaciones progresivas de Kurama.

### Fase 5 — Personajes y NPC

Aprovecharemos los modelos ya entregados, preparando sus esqueletos, animaciones y comportamientos individuales. La disponibilidad de un GLB se registra por separado de su función jugable.

| Personaje | Función inicial | Estado |
| --- | --- | --- |
| Naruto | Protagonista jugable | ✅ Controlable y animado. Rostro neutro, textura renovada y clips de combate avanzado. |
| Sasuke | Rival y personaje jugable | 🟡 Rival con animaciones esqueléticas propias hechas en Blender (`sasuke_anim.glb`), IA graduable y Chidori. Falta selección como personaje jugable. |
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
- [ ] 🟡 Efectos de chakra y partículas. Se añadieron partículas de impacto, carga de chakra, polvo al correr/aterrizar, ruptura de defensa y humo/tronco de sustitución (`vfx.gd`). Falta ampliar técnicas elementales en la fase 4.
- [ ] 🟡 Sonidos ambientales y de combate. Se añadieron efectos sonoros procedurales originales de combate (`audio_fx.gd`). Faltan sonidos ambientales de la aldea.
- [ ] 🟡 Interfaz profesional. Hay barras de vida, chakra, defensa, 4 troncos, indicadores 3D de enemigos, 10 iconos RPG con atajos/costes/enfriamientos, dificultad IA y mapa. Falta revisar escalado en resoluciones ultrapanorámicas.
- [ ] Menú principal y configuración gráfica.
- [ ] Optimización para mantener 60 FPS en equipos compatibles. Medir en PC y navegador, en calles, interiores, tejados y combates.
- [ ] Ejecutable de Windows.
- [x] Versión web optimizada para pruebas rápidas. Se versionó `export_presets.cfg` sin hilos (compatible con GitHub Pages) y la Beta 05 está publicada (`index.pck` de 27 MB).

## Orden de las próximas versiones

| Versión | Objetivo | Estado |
| --- | --- | --- |
| Beta 01 | Prototipo jugable | ✅ Entregada |
| Beta 02 | Primeras animaciones y distrito central | ✅ Entregada y ampliada en versiones posteriores |
| Beta 03 | Movimiento, físicas y cámara | ✅ Entregada. La 03.1 añadió ajustes de postura, rostro y zancada. |
| Beta 04 | Reconstrucción de Konoha | 🟡 Publicada con los pendientes de la fase 2 |
| Beta 05 | Combate avanzado (Fase 3 · Betas 05.1 a 05.4) | ✅ Entregada y validada con pruebas automáticas y captura visual |
| Beta 06 | Jutsus y transformaciones | 🟡 Beta 06.3 entregada. Faltan transformaciones y aprendizaje por rango. |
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

El orden original priorizó el control de Naruto en la Beta 03, la reconstrucción de Konoha en la Beta 04 y el sistema de combate completo en la Beta 05. Al terminar cada entrega, actualizar las casillas, enlazar las pruebas y dejar la siguiente tarea concreta.

## Primera tarea recomendada para el siguiente agente

**Beta 06.4 · Fase 4 — probar el primer estado de transformación.**

La Beta 06.3 incluye el duelo directo con B, 300 PV para Naruto y 360 para Sasuke, bloqueo perfecto, Katon, nuevos jutsus y cámara de combate ajustada. Sasuke encadena dos puñetazos por debajo de la mitad de vida y deja una pausa tras el segundo. Los costes y tiempos están en `JUTSUS` en `game.gd`. Mantener el acceso libre durante las pruebas. Cuando se implemente la progresión, separar el desbloqueo por rango del modo de práctica. El GLB del kart permanece en el repositorio y se excluye de la exportación web mientras no se use.

La **Beta 06.2** corrige la transición congelada de las animaciones de ataque. Godot ajusta las trayectorias de los brazos sobre los clips de Blender con `combat_arms.gd`. Al reproducir un ataque mediante `seek()` y velocidad cero, usa transición de duración cero para evitar que se mantenga la pose anterior. El Rasengan sigue la palma. Tanto Naruto como Sasuke levantan el arma y la sueltan al 60 % de la animación. `tools/check_combat.gd` mide el desplazamiento de los puños durante el juego y comprueba el origen y la identidad del proyectil.

[Ver fotogramas de Godot de los dos personajes durante los ataques](docs/combate062.jpg)

La Beta 06.1 parte de la 05.7. Corrige el clic de ataque y permite iniciar el duelo golpeando a Sasuke durante el recorrido. El Rasengan consume 35 de chakra y hace 38 de daño directo. Se probó a 1,6, 9 y 17,5 m en terreno despejado. El HUD distingue daño, guardia, recuperación y sustitución. Genin es la dificultad inicial y reduce un 40 % el daño recibido antes del redondeo. El Chidori mantiene su dirección inicial y deja una ventana para contraatacar. Se regeneraron ambos GLB animados en Blender.

1. ✅ Agotamiento y sellos de recarga implementados y probados en 06.1.
2. ✅ Dos clones aliados con el modelo de Naruto, flanqueo, distracción y ataques. Desaparecen al recibir un golpe, tras dos ataques o al cabo de siete segundos.
3. ✅ Rasengan gigante y Rasenshuriken con coste y enfriamiento. Pendiente el primer estado de transformación (Modo Sabio o manto de Kurama).
4. ✅ Ejecutar `godot4 --headless --fixed-fps 60 -s tools/check_jutsus.gd` además de las pruebas de combate, movimiento y aldea. Ampliar la prueba al incorporar transformaciones.

## Continuar desde el repositorio

En una copia limpia, revisa el estado antes de cambiar de rama. Si ya trabajas sobre la Beta 05 o una versión posterior, conserva los cambios locales y comprueba el historial antes de actualizar.

```bash
git status --short --branch
git fetch origin refs/heads/konoha-beta-1:refs/remotes/origin/konoha-beta-1
git switch -c fase4-jutsus origin/konoha-beta-1
```

Usa un nombre nuevo si esa rama ya existe. Abre `project.godot` en Godot 4, espera la importación y pulsa **F5**. La Beta 05 se probó con **Godot 4.7.2** en modo de compatibilidad. Blender 4.x y Python 3 solo hacen falta para regenerar las animaciones.

| Archivo o directorio | Responsabilidad |
| --- | --- |
| `main.tscn`, `game.gd` | Escena de inicio, movimiento, cámara dinámica, personajes, misión, combate y luz. |
| `enemy_ai.gd` | Luchadores enemigos (Sasuke y ninjas adicionales), animaciones esqueléticas, IA por dificultad, bloqueo/sustitución y rodeo de obstáculos. |
| `vfx.gd`, `audio_fx.gd` | Partículas de impacto/chakra/polvo, tronco de sustitución, proyectiles kunai/shuriken y efectos sonoros procedurales Web-safe. |
| `district.gd` | Construcción de la aldea, interiores, colisiones, puentes y pasarelas. |
| `hud.gd`, `ui/` | Interfaz RPG (10 habilidades, defensa, 4 troncos, dificultad IA), mapa e iconos. Actualizar también `docs/CONTROLES.md` si cambian las teclas. |
| `assets/characters/` | Modelos de personajes. `runner.glb` (Naruto) y `sasuke_anim.glb` (Sasuke) son las versiones animadas; `neutral.png` se aplica al rostro de Naruto. |
| `assets/world/`, `assets/props/` | Escenarios y objetos aportados (`kunai_naruto.glb` integrado en combate). Algunos GLB siguen pendientes de integración. |
| `export_presets.cfg` | Perfil reproducible de exportación Web sin hilos para GitHub Pages. |
| [Guía de Blender](https://github.com/thewason3/naruto-storm-open-world/blob/konoha-beta-1/tools/README.md) | Regeneración mediante `tools/motion.py`/`tools/bind.py` (Naruto) y `tools/sasuke_motion.py`/`tools/bind_sasuke.py` (Sasuke). Conservar la importación a 24 fps. |

### Pruebas y publicación

Ejecuta desde la raíz de la rama de desarrollo. Si el ejecutable se llama `godot`, sustituye `godot4` en los comandos.

```bash
godot4 --headless --import
godot4 --headless --fixed-fps 60 -s tools/check_motion.gd
godot4 --headless --fixed-fps 60 -s tools/check_village.gd
godot4 --headless --fixed-fps 60 -s tools/check_combat.gd
```

La primera prueba revisa la postura y la desviación del pie de apoyo. La segunda comprueba las entradas, salidas, pasarelas y cruces del río. La tercera valida todo el sistema de combate de la fase 3 (sincronización de impacto, bloqueo por paredes, fijación, guardia/ruptura, sustitución, lanzamiento aéreo, Chakra Dash, kunais, modo 1v3, victoria, derrota y reinicio). Las tres pasaron en la Beta 05 con 0 fallos.

- Para exportar la versión web sin hilos: `godot4 --headless --export-release "Web" build/web/index.html`.
- Para publicar, probar la exportación por HTTP, mantener separados el código y los archivos generados, y comprobar que GitHub Pages indique `built` para el commit correcto de `gh-pages`.
- Trabajar en entregas pequeñas. Registrar qué se probó, las limitaciones y el siguiente paso. Conservar las versiones anteriores y evitar regenerar recursos que no cambiaron.
