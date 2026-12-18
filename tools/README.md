## Movimientos de Naruto

El archivo `assets/characters/runner.glb` ya está preparado para Godot. Para regenerarlo desde la raíz del proyecto con Blender 4.3 y Python 3, ejecuta ambos comandos en orden.

```sh
blender -b --python-exit-code 1 -P tools/motion.py
python3 tools/bind.py
```

El primer paso crea la línea de tiempo a 24 fps. El segundo recupera las mallas, los pesos y las matrices de enlace originales. Espera a que terminen ambos pasos antes de importar en Godot. Si cambias la duración o el orden de los movimientos, actualiza CLIPS en game.gd.
