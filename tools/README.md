## Movimientos de Naruto

El archivo `assets/characters/runner.glb` ya está preparado para Godot. Para regenerarlo desde la raíz del proyecto con Blender 4.3 y Python 3, ejecuta ambos comandos en orden.

```sh
blender -b --python-exit-code 1 -P tools/motion.py
python3 tools/bind.py
```

El primer paso crea la línea de tiempo a 24 fps. El segundo recupera las mallas, los pesos y las matrices de enlace originales. Espera a que terminen ambos pasos antes de importar en Godot. Si cambias la duración o el orden de los movimientos, actualiza CLIPS en game.gd.

La animación comienza en el fotograma 1. Las zancadas de caminar, correr y trepar se miden en unidades del esqueleto antes de la escala 0.31. Mantén las longitudes de paso de motion.py sincronizadas con animate_hero en game.gd. Para revisar el apoyo de los pies y la postura después de importar, ejecuta `godot4 --headless --fixed-fps 60 -s tools/check_motion.gd`.

## Movimientos de Sasuke (Fase 3)

El archivo `assets/characters/sasuke_anim.glb` contiene las animaciones esqueléticas propias de Sasuke (combate, guardia, lanzamiento, golpe aéreo, kunai, Chidori, derribo y recuperación). Para regenerarlo desde la raíz del proyecto:

```sh
blender -b --python-exit-code 1 -P tools/sasuke_motion.py
python3 tools/bind_sasuke.py
```

Para validar el sistema de combate completo después de importar, ejecuta `godot4 --headless --fixed-fps 60 -s tools/check_combat.gd`.

