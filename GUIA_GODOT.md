# Crear contenido para Deck Builder Tutorial en Godot

Esta guía usa el Guerrero y tres ejercicios que puedes incorporar al proyecto desde Godot. Crearás la carta **Estocada**, el enemigo **Murciélago vigía** y el evento **Fuente del camino**. Los nombres de los campos del Inspector aparecen en inglés, tal como los genera Godot a partir de los scripts.

## 1. Orientarte y ejecutar el proyecto

Importa `project.godot` desde el gestor de proyectos. El archivo declara **Godot 4.7** y el renderizador **Mobile**. Una vez dentro, pulsa **F5**. En esta copia, la escena principal es `scenes/run/run.tscn` y su recurso `run_startup.tres` inicia una partida nueva con el Guerrero directamente en el mapa. El primer piso ofrece combates. Entra en uno, arrastra una carta de objetivo único hasta un enemigo, suéltala y termina el turno para ver cómo responde.

Trabajarás con tres paneles del editor:

| Panel | Qué haces ahí |
| --- | --- |
| **Sistema de archivos** / **FileSystem** | Busca, duplica y abre archivos. Arrastra recursos desde aquí al Inspector. |
| **Escena** / **Scene** | Selecciona nodos, instancia escenas y organiza enemigos, botones y rótulos. |
| **Inspector** | Edita propiedades de un nodo o de un recurso. Haz clic sobre un recurso asignado para desplegar sus campos. |

Un `.tres` guarda datos reutilizables, un `.tscn` guarda un árbol de nodos y un `.gd` define comportamiento. Cambiar el coste de una carta se hace en el Inspector. Cambiar lo que hace al jugarse requiere editar su script en la pestaña **Script**. Para duplicar un archivo, usa **Duplicar** en el menú contextual de **FileSystem**. En los arrays del Inspector, aumenta **Size** y arrastra el archivo al elemento vacío. Guarda los cambios antes de ejecutar.

**F6** sirve para previsualizar escenas independientes. Para probar reglas, entra desde el mapa con **F5**. La partida inyecta el personaje, el oro y otros datos que una escena aislada necesita. En particular, el botón de batalla de `DebugButtons` solo abre la vista y omite la inicialización de un encuentro real. Una partida nueva escribe en `user://savegame.tres`. Si quieres conservar una partida previa, haz una copia de ese archivo antes de probar.

## 2. Crear una carta del Guerrero

**Ejercicio.** Estocada cuesta 1 de maná y hace 8 de daño a un enemigo antes de bloqueos y modificadores.

1. En `characters/warrior/cards/`, duplica `warrior_axe_attack.tres` como `warrior_estocada.tres`. Duplica también `warrior_axe_attack.gd` como `warrior_estocada.gd`. La copia del recurso sigue apuntando al script original hasta que cambies su referencia.
2. Selecciona `warrior_estocada.tres` en **FileSystem**. En la propiedad **Script** del Inspector, asigna `warrior_estocada.gd`. Mantiene la clase base `Card`, así que aparecen los mismos campos.
3. En **Card Attributes**, pon **Id** a `warrior_estocada`, **Type** a **Attack**, **Rarity** a **Common**, **Target** a **Single Enemy**, **Cost** a `1` y deja **Exhausts** desmarcado. En **Card Visuals**, conserva o cambia el icono y el sonido. Usa este texto en **Tooltip Text**, conservando el marcador `%s` que emplean las funciones del script:

   ```text
   [center]Estocada
   Inflige [color="ff0000"]%s[/color] de daño.[/center]
   ```

4. Abre `warrior_estocada.gd` en el editor de scripts. Cambia `var base_damage := 6` por `var base_damage := 8`. Conserva `apply_effects()` y las funciones del tooltip para que el daño siga usando los modificadores del proyecto. El recurso `Card` actual carece de un campo independiente para el nombre visible, por eso el ejercicio lo incluye en el tooltip.
5. Abre `characters/warrior/warrior_starting_deck.tres`, despliega **Cards** y añade la carta. Para verla con seguridad en el primer turno, durante la prueba apunta temporalmente todas las entradas del mazo inicial a Estocada. Después restaura la composición que quieras.
6. Pulsa **F5**, abre el mazo desde la barra superior y entra en el primer combate. Comprueba el tooltip, apunta a un enemigo y verifica que gastas 1 de maná y que el daño se aplica al objetivo elegido.
7. Si Estocada debe aparecer como recompensa y en la tienda, añádela también a **Cards** de `warrior_draftable_cards.tres`. Puedes usar solo este segundo recurso si quieres que el jugador la consiga durante la partida.

Para crear cartas con otras mecánicas, abre `warrior_block.gd` para ver cómo ganar bloqueo, `warrior_trickster.gd` para combinar bloqueo y robo y `warrior_true_strength.gd` como ejemplo de un estado. Elige el **Target** según el efecto. Usa **Self** para aplicar un efecto al jugador, **Single Enemy** para elegir un enemigo, **All Enemies** para afectar al grupo enemigo y **Everyone** para incluir también al jugador. **Exhausts** retira la carta de la circulación durante ese combate. El gestor del jugador también retira automáticamente las cartas **Power** después de jugarlas.

## 3. Crear un enemigo y convertirlo en un encuentro

**Ejercicio.** El Murciélago vigía tiene 18 de vida, ataca dos veces por 5 y a veces se protege con 4 de bloqueo.

### Datos e IA del enemigo

1. En `enemies/bat/`, duplica `bat_enemy.tres` como `bat_vigia.tres` y `bat_enemy_ai.tscn` como `bat_vigia_ai.tscn`.
2. Abre `bat_vigia.tres`. En el Inspector ajusta **Max Health** a `18`, elige una textura para **Art** o conserva la del murciélago y arrastra `bat_vigia_ai.tscn` a **AI**.
3. Abre `bat_vigia_ai.tscn`. En **Scene**, selecciona **BatAttackAction**. Ajusta **Damage** a `5` y conserva **Type** como **Chance Based** y **Chance Weight** en `3`. En **Intent**, conserva el texto `2x%s`. El script original ejecuta dos golpes y rellena el marcador al mostrar la intención.
4. Selecciona **BatBlockAction** y conserva **Block** en `4` y **Chance Weight** en `1`. Con esos pesos, ataque y bloqueo se sortean en proporción 3 a 1. Si más adelante cambias el bloqueo, actualiza también **Intent > Base Text**, que en esta acción es un texto fijo. Si una modificación del recurso de intención se refleja en otra acción, usa **Make Unique** en el menú del recurso antes de editarlo.
5. Guarda. El nodo raíz usa `EnemyActionPicker`. Si luego quieres una reacción especial, como defenderse cuando le queda poca vida, toma como referencia `crab_mega_block_action.gd`. El selector evalúa primero las acciones **Conditional** en orden de nodos, luego sortea entre las **Chance Based**. Mantén al menos una acción aleatoria de respaldo con peso positivo.

### Encuentro y mapa

1. Duplica `battles/tier_0_crab.tscn` como `tier_0_bat_vigia.tscn`. Abre la copia y selecciona su hijo **Enemy**. Arrastra `bat_vigia.tres` al campo **Stats**. Coloca el enemigo en la vista 2D o deja la posición original. Para añadir otro, instancia `scenes/enemy/enemy.tscn` como hijo directo de la raíz, asigna su **Stats** y sepáralo visualmente del primero. Cada hijo directo del encuentro debe ser un nodo Enemy.
2. Duplica `battles/tier_0_crab.tres` como `tier_0_bat_vigia.tres`. En el Inspector, deja **Battle Tier** a `0`, pon **Weight** a `1` o a otro valor positivo y comprueba que **Gold Reward Min** no supere a **Gold Reward Max**. Arrastra tu escena de encuentro al campo **Enemies**.
3. Abre `battles/battle_stats_pool.tres` y añade el nuevo `.tres` al array **Pool**. El mapa usa el nivel 0 para combates tempranos, el 1 para combates posteriores y el 2 para el jefe. El peso se compara con los demás encuentros del mismo nivel.
4. Para garantizar la prueba en el primer piso, anota los pesos de los otros encuentros de nivel 0 que están en **Pool** y ponlos temporalmente a cero. Deja con peso positivo el encuentro nuevo y conserva los encuentros de otros niveles. Pulsa **F5**, entra en el primer combate y comprueba vida, selección como objetivo, intención y daño. Si quieres observar el bloqueo enseguida, durante una prueba pon el peso del ataque a cero y deja el del bloqueo positivo. Restaura los pesos al terminar.

## 4. Crear un evento con una elección

**Ejercicio.** En Fuente del camino puedes pagar 10 de oro para recuperar hasta 6 de vida, o seguir sin pagar.

1. Duplica `scenes/event_rooms/gamble_event.tscn` como `fuente_del_camino.tscn` y `gamble_event.gd` como `fuente_del_camino.gd`. Abre el nuevo `.tscn`, selecciona el nodo raíz y asigna la copia del script al campo **Script**.
2. Dentro de **VBoxContainer**, cambia el texto del **Label** a «Una fuente brilla junto al camino». Cambia **Text** de **FiftyButton** a «Pagar 10 de oro y curar 6» y el de **SkipButton** a «Seguir». Elimina **ThirtyButton** del árbol. Conserva los nombres de nodo **FiftyButton** y **SkipButton** para seguir el ejercicio literalmente. **FiftyButton** ya tiene acceso por nombre único en la escena.
3. Abre el nuevo `.gd` y reemplaza su contenido por este código:

   ```gdscript
   extends EventRoom

   @onready var heal_button: EventRoomButton = %FiftyButton
   @onready var skip_button: EventRoomButton = %SkipButton


   func setup() -> void:
       heal_button.disabled = run_stats.gold < 10
       heal_button.event_button_callback = buy_healing
       skip_button.visible = true


   func buy_healing() -> void:
       run_stats.gold -= 10
       character_stats.heal(6)
   ```

   Usa tabulaciones o deja que el editor ajuste la sangría de forma consistente. Al entrar desde el mapa, `Run` asigna `character_stats` y `run_stats` y después llama a `setup()`. El botón de evento ejecuta su callback y emite la señal de salida al mapa. «Seguir» solo emite la salida. `heal()` ya limita la vida a la máxima.
4. Abre `scenes/event_rooms/event_room_pool.tres`, aumenta el tamaño del array **Event Rooms** y arrastra la nueva escena al hueco. Cada entrada del array puede salir cuando el generador asigna una sala de evento.
5. Para comprobarla con rapidez, deja temporalmente solo la nueva escena en **Event Rooms** y crea una partida nueva. Tras el primer combate, elige un camino que alcance un nodo de evento con icono de evento (usa la textura `art/rarity.png`). Si quieres forzar el tipo de sala durante la prueba, en `scenes/map/map_generator.gd` pon temporalmente a `0.0` los pesos `MONSTER_ROOM_WEIGHT`, `SHOP_ROOM_WEIGHT` y `CAMPFIRE_ROOM_WEIGHT`, manteniendo positivo `EVENT_ROOM_WEIGHT`. Los pisos fijos conservan sus tipos y las salas intermedias elegibles serán eventos. Restaura el array y los pesos al acabar.
6. Prueba «Seguir» y el pago en entradas distintas. Verifica que el oro baja en 10, que la vida aumenta hasta el máximo y que ambos botones devuelven al mapa. Para comprobar el estado sin oro, el valor inicial se define como `STARTING_GOLD` en `custom_resources/run_stats.gd`. Puedes bajarlo temporalmente y evitar recoger oro antes de llegar al evento.

## 5. Dar forma a tu juego

| Si quieres cambiar… | Abre… | Qué ajustar |
| --- | --- | --- |
| El personaje que estás probando | `scenes/run/run_startup.tres` | **Picked Character** y **Type > New Run**. |
| Vida, energía y cartas por turno | `characters/warrior/warrior.tres` | **Max Health**, **Max Mana**, **Cards Per Turn**. Cambia **Art** para el sprite de combate y **Portrait** para el selector. |
| Un personaje con su propio estilo | Duplica `warrior.tres` y sus dos archivos de mazo | Asigna las dos copias en **Starting Deck** y **Draftable Cards** y selecciona el nuevo personaje en **Run Startup** para probarlo. Los recursos actuales del Asesino y del Mago comparten el mazo inicial del Guerrero y tienen sin asignar **Draftable Cards** y **Starting Relic**. Usa el Guerrero como base completa. |
| Cuántas cartas ofrecer al ganar y qué rareza tienen | `custom_resources/run_stats.gd` | Constantes `BASE_CARD_REWARDS` y pesos `BASE_*_WEIGHT`. La partida crea su propio `RunStats`. |
| Una reliquia inicial o disponible durante la partida | `relics/`, el personaje, `scenes/shop/shop.tscn` y `scenes/treasure/treasure.tscn` | Parte de una pareja `.tres` y `.gd`. Asigna la copia a **Starting Relic** para que se equipe al comenzar, o añádela a **Shop Relics** y **Treasure Relic Pool**. Los campos **Type** y **Character Type** controlan cuándo se activa y para qué personajes puede aparecer. |
| Apariencia de cartas y textos | `scenes/ui/card_visuals.tscn`, `scenes/ui/card_tooltip_popup.tscn` y `main_theme.tres` | Modifica la presentación común de las cartas o el tema del proyecto. En **Project Settings > Display > Window** puedes revisar la resolución base de 256 × 144 y el escalado. |
| Ritmo y dificultad del mapa | `scenes/map/map_generator.gd` y `battles/battle_stats_pool.tres` | Los pesos de sala definen qué tipos salen. Los niveles y pesos de encuentro definen qué combates pueden aparecer dentro de cada tramo. |

Para una primera versión jugable, empieza con un ataque básico, una defensa, una carta de robo y una carta que combine con otra. Diseña dos enemigos que exijan decisiones distintas y un evento que obligue a elegir entre recursos. Prueba una ruta completa desde el primer combate hasta el jefe antes de ampliar el catálogo. Anota en cada prueba si la intención del enemigo te permite decidir, cuántos turnos dura el combate y con cuánta vida sales.

## Si un cambio no se refleja

- **La carta no sale en la mano.** Revisa que el recurso esté en el mazo inicial del personaje activo. Las cartas disponibles para recompensas se guardan en otro array.
- **La carta muestra otro daño o no hace nada.** Comprueba qué script tiene asignado el `.tres` y que coincidan el **Target**, el efecto y los marcadores del tooltip.
- **El enemigo no aparece.** Comprueba la cadena **Pool → BattleStats → Enemies → nodo Enemy → Stats → AI** y vuelve a generar el mapa.
- **El evento no aparece.** Verifica que añadiste el `.tscn` a **Event Rooms**. En una partida guardada, las salas ya tienen su escena asignada.
- **El botón del evento da error.** Revisa el nombre del nodo, su marca de nombre único para la referencia con `%` y que instancia `event_room_button.tscn`.
- **Una vista aislada sale vacía.** Entra a través del mapa y mira **Output** y **Debugger**. Empieza por el primer error y abre el archivo y la línea que indica Godot.
