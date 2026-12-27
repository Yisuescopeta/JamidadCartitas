class_name BossBattle
extends Battle

@onready var flecha: Line2D = $CardTargetSelector/CanvasLayer/CardArc

var jugador_iluminado: Player
var segunda_fase := false

func cambiar_enemigo(enemigo: Enemy) -> void:
	enemigo.esta_en_b = not enemigo.esta_en_b
	enemigo.sprite_2d.flip_h = enemigo.esta_en_b
	cambiar_objetivo_enemigo(enemigo)

func start_battle() -> void:
	super.start_battle()

	configurar_zonas_boss()


func configurar_zonas_boss() -> void:
	var boss := obtener_boss()

	if boss == null:
		return
	boss.stats.stats_changed.connect(comprobar_fase.bind(boss))
	var ancho := get_viewport_rect().size.x
	var division := to_local(boss.global_position).x

	var limite_superior := 9.0
	var limite_inferior := 101.0

	var alto := limite_inferior - limite_superior
	var centro_y := limite_superior + alto / 2

	var izquierda := $CardDropAreaAbajo/CollisionShape2D as CollisionShape2D
	var derecha := $CardDropAreaArriba/CollisionShape2D as CollisionShape2D

   
	var forma_izquierda := RectangleShape2D.new()

	forma_izquierda.size = Vector2(division, alto)

	izquierda.shape = forma_izquierda
	izquierda.position = Vector2(division / 2, centro_y)

	var forma_derecha := RectangleShape2D.new()

	forma_derecha.size = Vector2(ancho - division, alto)

	derecha.shape = forma_derecha
	derecha.position = Vector2(division + (ancho - division) / 2,centro_y)

	$CardDropAreaAbajo/ZonaDropeo.adaptar_a_colision()
	$CardDropAreaArriba/ZonaDropeo.adaptar_a_colision()

func obtener_boss() -> Enemy:
	for enemigo in enemy_handler.get_children():
		if enemigo is Enemy and not enemigo.is_queued_for_deletion():
			if enemigo.stats.health > 0:
				return enemigo

	return null


func obtener_atacante() -> Player:
	var boss := obtener_boss()

	if boss == null:
		return null

	var cursor := get_global_mouse_position()
	var zona := $CardDropAreaAbajo/CollisionShape2D as CollisionShape2D
	var forma := zona.shape as RectangleShape2D

	if absf(zona.get_local_mouse_position().y) > forma.size.y / 2:
		return null

	if not get_viewport_rect().has_point(get_viewport().get_mouse_position()):
		return null

	if cursor.x < boss.global_position.x:
		return $Player

	return $Player2


func mostrar_ataque(ui: CardUI) -> void:
	limpiar_ataque(ui)

	var aliado := obtener_atacante()
	var boss := obtener_boss()

	if aliado == null or boss == null:
		return

	var propietario: Player = jugador_por_propietario.get(ui.card.dueno)
	var ayuda := aliado != propietario

	var inicio := aliado.global_position
	var destino := boss.global_position
	var direccion := inicio.direction_to(destino)

	inicio += direccion * 12
	destino -= direccion * 12

	var lateral := direccion.orthogonal()

	flecha.points = PackedVector2Array([
		inicio,
		destino,
		destino - direccion * 6 + lateral * 4,
		destino,
		destino - direccion * 6 - lateral * 4
	])

	flecha.default_color = Color.GOLD if ayuda else Color.CYAN

	jugador_iluminado = aliado
	aliado.sprite_2d.self_modulate = Color(1.5, 1.5, 1.5)

	var coste := ui.card.cost

	if ayuda:
		coste += ui.card.costeExtra

	ui.card_visuals.cost.text = str(coste)

	if coste > ui.char_stats.mana:
		flecha.default_color = Color.RED

func comprobar_fase(boss: Enemy) -> void:
	if boss.stats.health <= 0:
		get_tree().change_scene_to_file.call_deferred(
			"res://scenes/battle/Boss_battle_animacion.tscn"
		)
		return

	if segunda_fase:
		return

	if boss.stats.health <= boss.stats.max_health * 0.5:
		segunda_fase = true

		boss.sprite_2d.texture = preload(
			"res://art/frog/frog_enraged.png"
		)

		var bonus := ModifierValue.create_new_modifier(
			"fase2",
			ModifierValue.Type.FLAT
		)

		bonus.flat_value = 5

		boss.modifier_handler.get_modifier(
			Modifier.Type.DMG_DEALT
		).add_new_value(bonus)

func limpiar_ataque(ui: CardUI) -> void:
	flecha.clear_points()

	if is_instance_valid(jugador_iluminado):
		jugador_iluminado.sprite_2d.self_modulate = Color.WHITE

	jugador_iluminado = null
	ui.card_visuals.cost.text = str(ui.card.cost)
