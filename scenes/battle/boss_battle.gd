class_name BossBattle
extends Battle

@onready var flecha: Line2D = $CardTargetSelector/CanvasLayer/CardArc

var jugador_iluminado: Player


func cambiar_enemigo(enemigo: Enemy) -> void:
	enemigo.esta_en_b = not enemigo.esta_en_b
	enemigo.sprite_2d.flip_h = not enemigo.esta_en_b
	enemigo.num_changes += 1
	cambiar_objetivo_enemigo(enemigo)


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


func limpiar_ataque(ui: CardUI) -> void:
	flecha.clear_points()

	if is_instance_valid(jugador_iluminado):
		jugador_iluminado.sprite_2d.self_modulate = Color.WHITE

	jugador_iluminado = null
	ui.card_visuals.cost.text = str(ui.card.cost)
