# Biblia de Diseño e Investigación — Naruto Storm: Mundo Abierto (Godot 4)

Este documento reúne la investigación sobre el universo de **Naruto**, cómo funcionan los juegos de la saga **Naruto: Ultimate Ninja Storm**, los miembros clave de **Konoha**, y cómo adaptaremos las **misiones** y la **progresión** a nuestro juego 3D de mundo abierto.

---

## 1. ¿Qué es Naruto? (Universo y Reglas del Mundo)

- **El Mundo Shinobi:** Está dividido en las **Cinco Grandes Naciones Shinobi** (País del Fuego, Viento, Agua, Rayo y Tierra). Cada nación tiene una aldea oculta liderada por un **Kage**.
- **Konohagakure (Aldea Oculta entre las Hojas):** Ubicada en el País del Fuego y liderada por el **Hokage**. Su rasgo más icónico es el **Monumento de los Hokages** tallado en la montaña que domina toda la aldea, rodeada de bosques densos y murallas.
- **El Chakra:** Energía vital (física + espiritual) que todo ninja moldea mediante sellos de mano para ejecutar técnicas:
  - **Taijutsu:** Combate cuerpo a cuerpo (puños, patadas, velocidad, agilidad).
  - **Ninjutsu:** Técnicas con chakra (clones de sombra, Rasengan, Chidori, bolas de fuego, sustitución).
  - **Genjutsu:** Ilusiones que confunden los sentidos del rival.
  - **Naturalezas de Chakra:** Fuego (Katon), Viento (Futon), Rayo (Raiton), Tierra (Doton) y Agua (Suiton).
- **Jerarquía de Rangos Shinobi:**
  1. **Estudiante de Academia** → Aprendiendo fundamentos.
  2. **Genin** → Nivel inicial en equipos de 3 + 1 sensei Jonin (misiones Rango D y C).
  3. **Chunin** → Líderes tácticos de escuadrón (misiones Rango C y B).
  4. **Jonin / Jonin Especial** → Ninjas de élite (misiones Rango A y S).
  5. **ANBU / Sannin** → Fuerzas especiales y ninjas legendarios.
  6. **Hokage** → El shinobi más fuerte y respetado, protector de la aldea.

---

## 2. ¿Cómo funciona *Naruto: Ultimate Ninja Storm*?

La saga *Storm* (CyberConnect2) triunfa porque logra que **pelear y moverse se sienta exactamente como el anime**, con controles accesibles pero con mucha profundidad táctica.

### A. Sistema de Combate (El corazón de Storm)
1. **Combos con 1 botón + Dirección:**
   - Un solo botón de ataque (`O` / `B` / Clic Izq.) encadena combos espectaculares de 4 a 6 golpes.
   - Inclinar el stick/dirección (**Arriba, Abajo o Neutro**) en medio del combo cambia el **remate** (lanzar al aire para combo aéreo, estampar contra el suelo o empujar lejos).
2. **Barra de Chakra y Carga de Chakra:**
   - Mantener el botón de Chakra (`Triángulo` / `Y` / `C`) carga la barra azul con aura alrededor del personaje.
   - **Toque de Chakra + Ataque** = **Jutsu** (ej. Rasengan, Chidori, Bola de Fuego).
   - **Doble toque de Chakra + Ataque** = **Jutsu Definitivo / Ougi** (cinemática + daño masivo).
   - **Toque de Chakra + Salto** = **Chakra Dash** (impulso ultra rápido hacia el enemigo para iniciar o **cancelar/extender combos**).
   - **Toque de Chakra + Shuriken** = **Shuriken de Chakra** (más rápidos y con mayor impacto).
3. **Jutsu de Sustitución (Kawarimi) — 4 Barras/Troncos:**
   - Mecánica clave de *Storm 2/3/4*: tienes **4 cargas de sustitución** que se recargan solas con el tiempo cuando no recibes golpes.
   - Al pulsar Sustitución (`L2` / `LT` / `Q`) justo al recibir un golpe, desapareces en una nube de humo dejando un **tronco** y apareces **detrás del rival** para contraatacar.
   - La estrategia de Storm gira en torno a **gastar las sustituciones del rival** antes de lanzar tu combo largo o tu Ultimate.
4. **Guardia, Rompe-Guardia y Contraataque:**
   - Mantener Guardia (`R2` / `RT` / `Shift` o Clic Der.) bloquea golpes, pero el escudo cambia de color (azul → amarillo → rojo) hasta romperse (**Guard Break**), dejándote aturdido.
   - **Ninja Move (Esquive lateral):** Saltar + dirección permite dar saltos acrobáticos alrededor del rival.
5. **Despertar (Awakening):**
   - Cuando tu vida baja o cargas al máximo el medidor, puedes activar el **Modo Despertar** (ej. Manto del Zorro de 9 Colas / Modo Sabio / Sharingan), cambiando tu aura, velocidad y ataques temporalmente.
6. **Apoyos / Equipo (Support Drive):**
   - Puedes llevar hasta **2 compañeros de equipo** que entran a lanzar su jutsu de apoyo o te protegen al cargar chakra (y en *Storm 4* incluso puedes cambiar de líder en medio del combo).

### B. Exploración Libre (Lo mejor de *Storm 1, 2 y 3* llevado a Mundo Abierto)
- En *Storm 1* podías correr libremente por toda Konoha, saltar sobre los tejados, hacer **carreras ninja**, destruir puertas selladas con Rasengan, recolectar pergaminos y aceptar misiones por la aldea.
- **Cómo lo mejoraremos en nuestro juego:**
  - Sin pantallas de carga entre calles: **Konoha continua y explorable** (tejados, calle principal, Torre del Hokage, Campo de Entrenamiento, Bosque de la Muerte / afueras).
  - **Movimiento libre ninja:** Sprint rápido, salto doble, Chakra Dash en exploración, correr por paredes/árboles y combate **en tiempo real en el mismo mapa** (sin obligar a cortar siempre a una arena cerrada, o entrando en zona de combate fluida al fijar enemigos).

---

## 3. Miembros de la Aldea de Konoha y su Rol en el Juego

Organizados por equipos y funciones dentro de Konoha para que la aldea se sienta viva:

### Equipo 7 (Protagonistas)
- **Naruto Uzumaki:** Protagonista. Estilo rápido y ofensivo. *Jutsus:* Clones de Sombra, Rasengan, Odama Rasengan. *Despertar:* Chakra de Kurama (Kyubi) / Modo Sabio.
- **Sasuke Uchiha:** Rival/aliado veloz y técnico. *Jutsus:* Estilo de Fuego (Bola de Fuego), Chidori. *Despertar:* Sharingan / Marca Maldita.
- **Sakura Haruno:** Fuerza física brutal + ninja médico. *Jutsus:* Golpe de Flor de Cerezo (rompe suelo), curación de equipo.
- **Kakashi Hatake (Sensei):** Mentor del Equipo 7. *Rol en aldea:* Entrenador de misiones iniciales y desafíos de combate. *Jutsus:* Raikiri (Corte Relámpago), Invocación de perros ninja, Kamui.

### Equipo 8 (Rastreo y Reconocimiento)
- **Hinata Hyuga:** Puño Suave (Byakugan), ataques rápidos que drenan chakra. *Rol en aldea:* Misiones de búsqueda y exploración.
- **Kiba Inuzuka y Akamaru:** Velocidad y ataques combinados (Colmillo sobre Colmillo). *Rol:* Misiones de patrulla y caza en el bosque.
- **Shino Aburame:** Control de insectos (ataque a media distancia / drenaje).
- **Kurenai Yuhi (Sensei):** Especialista en Genjutsu.

### Equipo 10 (Ino-Shika-Cho)
- **Shikamaru Nara:** Estratega brillante. *Jutsus:* Posesión de Sombra (inmoviliza enemigos). *Rol en aldea:* Da misiones tácticas y de investigación.
- **Choji Akimichi:** Tanque cuerpo a cuerpo (Bola Humana / Expansión). *Rol:* Suele estar cerca de restaurantes/Ichiraku.
- **Ino Yamanaka:** Apoyo y control mental. *Rol:* Florería Yamanaka (vende ingredientes/objetos de apoyo).
- **Asuma Sarutobi (Sensei):** Cuchillas de chakra de viento.

### Equipo Guy (Especialistas en Taijutsu y Armas)
- **Rock Lee:** Velocidad extrema y Taijutsu puro (sin ninjutsu). *Despertar:* Puertas Internas (Loto Primario/Oculto). *Rol:* Retos de velocidad y resistencia.
- **Neji Hyuga:** Defensa perfecta (Rotación / 64 Palmas). *Rol:* Retos de duelo en el campo de entrenamiento.
- **Tenten:** Maestra en armas y herramientas ninja. *Rol en aldea:* **Tienda de Herramientas Ninja** (vende kunais explosivos, bombas de humo, píldoras de chakra).
- **Might Guy (Sensei):** Desafíos extremos de entrenamiento ninja.

### Liderazgo, Maestros y NPCs Clave de la Aldea
- **Tsunade (5ª Hokage) / Hiruzen Sarutobi (3er Hokage) + Shizune:** Ubicados en la **Torre del Hokage**. Entregan las **Misiones Oficiales (Rangos D a S)** y promueven tu Rango Shinobi.
- **Jiraiya (Sannin):** Maestro itinerante. Enseña/mejora jutsus avanzados (como el Rasengan y sus variantes).
- **Iruka Umino:** En la **Academia Ninja**. Tutoriales básicos de combate, sustitución y movimiento.
- **Teuchi y Ayame (Ichiraku Ramen):** Puesto de Ramen icónico. Comer ramen **restaura salud y otorga buffs temporales** (más ataque, regeneración de chakra o más Ryo en misiones).
- **Guardias de la Puerta (Izumo y Kotetsu):** En la entrada de Konoha; dan acceso a las zonas exteriores (Bosque, Puente, Valle del Fin) y alertas de amenazas.
- **Enemigos del Mundo Abierto:** Bandidos, Ninjas Renegados (Nukenin), Ninjas del Sonido, y Jefes (Zabuza, Orochimaru, miembros de Akatsuki como Itachi/Kisame/Pain según la fase del juego).

---

## 4. Sistema de Misiones (Estilo Konoha)

Las misiones se dividen oficialmente en **5 rangos**, disponibles en la **Oficina del Hokage**, el **Tablón de Misiones** o hablando con NPCs de la aldea:

| Rango | Tipo de Misión | Ejemplos en el Juego | Recompensa |
| :--- | :--- | :--- | :--- |
| **Rango D** | Tareas locales en Konoha (sin combate letal) | Atrapar al gato Tora por los tejados, entregar ramen de Ichiraku a tiempo, entrenar con Kakashi (los cascabeles), recoger pergaminos. | Ryo bajo + EXP + tutoriales |
| **Rango C** | Escolta y limpieza básica | Escoltar a un comerciante fuera de la aldea, derrotar bandidos en el bosque, patrullar la muralla de Konoha. | Ryo medio + Herramientas Ninja |
| **Rango B** | Combate contra ninjas enemigos | Enfrentar escuadrones de Ninjas Renegados, recuperar un pergamino robado, duelos contra rivales de Konoha. | Ryo alto + Nuevos Jutsus |
| **Rango A** | Amenazas graves para la aldea | Defender la entrada de Konoha de una invasión, emboscadas de ninjas de élite / Sonido, misiones de rescate. | Mucho Ryo + Despertar / Personajes jugables |
| **Rango S** | Jefes legendarios / Historia principal | Combates tipo jefe contra miembros de **Akatsuki**, Sannin o duelos icónicos (ej. Valle del Fin) con fases especiales. | Recompensas únicas + Rango Jonin/Leyenda |

Además, al terminar cada misión de combate se evalúa tu desempeño (**Rango S, A, B, C**) según vida restante, combos y uso de jutsus, igual que en *Storm*.

---

## 5. Sistema de Progresión del Jugador

Para que el mundo abierto enganche y motive a explorar:

1. **Rango Shinobi (Progreso Principal):**
   - Empiezas como **Genin** → completas misiones y exámenes/retos → asciendes a **Chunin** → **Jonin** → **Héroe de Konoha**.
   - Subir de rango desbloquea nuevas zonas del mapa y misiones de rango superior (B, A, S).
2. **Economía en Ryo (Moneda de Naruto):**
   - Se gana completando misiones, derrotando enemigos y encontrando cofres/pergaminos por los tejados.
   - Se gasta en:
     - **Ichiraku Ramen** (curación y potenciadores temporales).
     - **Tienda de Tenten** (kunais explosivos, sellos, bombas de humo, píldoras de chakra/salud).
     - **Mejoras de equipo** (aumentar capacidad de shurikens o velocidad de recarga de chakra).
3. **Desbloqueo y Mejora de Jutsus (Pergaminos de Técnica):**
   - Al entrenar con maestros (Kakashi, Jiraiya, Guy, Tsunade) o subir de nivel, desbloqueas jutsus nuevos y mejoras los existentes (ej. *Rasengan* → *Odama Rasengan* → *Rasenshuriken*).
4. **Personajes Jugables y Vínculos (Sistema de Equipo):**
   - Al ayudar a miembros de la aldea (Sasuke, Sakura, Kakashi, Rock Lee, Hinata, Shikamaru), subes tu **Vínculo** con ellos, desbloqueándolos como **compañeros de apoyo** o **personajes jugables** en exploración libre y combate.
5. **Coleccionables de Exploración:**
   - **Pergaminos Ocultos** en los tejados y montañas (dan puntos de habilidad/jutsus).
   - **Fragmentos de Chakra** repartidos por Konoha (recompensa por parkour ninja).
   - **Cartas de Información Ninja** (coleccionables clásicos de Storm).

---

## 6. Hoja de Ruta de Desarrollo (Godot 4)

- **Fase 1 (Vertical Slice):** Integrar tus `.glb` de personajes y la aldea de Konoha + completar partes faltantes de la aldea + movimiento ninja + combate base (combo, Chakra Dash, Sustitución de 4 troncos, Rasengan, Shuriken) + 1 enemigo IA + HUD estilo Storm.
- **Fase 2 (Aldea Viva y Misiones):** NPCs de Konoha (Hokage, Kakashi, Ichiraku, Tenten), sistema de diálogos, Tablón de Misiones (Rango D y C), economía en Ryo y tienda básica.
- **Fase 3 (Progresión Completa y Jefes):** Subida de rango (Genin → Chunin → Jonin), desbloqueo de jutsus y personajes de apoyo, Modo Despertar, misiones Rango B/A/S y expansión del mapa fuera de Konoha.
