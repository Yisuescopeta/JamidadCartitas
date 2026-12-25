extends CardState


func enter() -> void:
	var aliado := aliado_bajo_el_cursor()

	var capa_batalla := get_tree().get_first_node_in_group("ui_layer")
	var batalla_boss: BossBattle = null

	if capa_batalla:
		batalla_boss = capa_batalla.get_parent() as BossBattle

	
	if batalla_boss != null and card_ui.card.target in [Card.Target.SINGLE_ENEMY,Card.Target.ALL_ENEMIES,Card.Target.ENEMIGOS_ZONA_DROPEADA]:
		var boss := batalla_boss.obtener_boss()
		aliado = batalla_boss.obtener_atacante()

		if aliado == null or boss == null:
			return

		card_ui.targets.clear()
		card_ui.targets.append(boss)

	elif card_ui.card.target == Card.Target.ENEMIGOS_ZONA_DROPEADA:
		if aliado == null:
			return

		card_ui.targets.clear()

		var arriba := aliado == capa_batalla.get_parent().get_node("Player2")

		for enemigo in get_tree().get_nodes_in_group("enemies"):
			if enemigo.esta_en_b == arriba and enemigo.stats.health > 0:
				card_ui.targets.append(enemigo)

	
	if card_ui.card.target == Card.Target.ALIADO_CARTA_DROPEADA:
		if aliado == null:
			return

		card_ui.targets.clear()
		card_ui.targets.append(aliado)

	if card_ui.targets.is_empty():
		return

	var single_targeted := card_ui.card.is_single_targeted()
	var first_target_is_enemy := card_ui.targets[0] is Enemy

	if single_targeted and not first_target_is_enemy:
		return

	Events.tooltip_hide_requested.emit()
	card_ui.play(aliado)


func post_enter() -> void:
	transition_requested.emit(self, CardState.State.BASE)


func aliado_bajo_el_cursor() -> Player:
	var capa_batalla := get_tree().get_first_node_in_group("ui_layer")

	if capa_batalla == null:
		return null

	var batalla := capa_batalla.get_parent()
	var zona_arriba := batalla.get_node("CardDropAreaArriba/CollisionShape2D") as CollisionShape2D
	var zona_abajo := batalla.get_node("CardDropAreaAbajo/CollisionShape2D") as CollisionShape2D

	if cursor_dentro_de(zona_arriba):
		return batalla.get_node("Player2") as Player

	if cursor_dentro_de(zona_abajo):
		return batalla.get_node("Player") as Player

	return null


func cursor_dentro_de(colision: CollisionShape2D) -> bool:
	var forma := colision.shape as RectangleShape2D
	var limites := Rect2(-forma.size * 0.5, forma.size)

	return limites.has_point(colision.get_local_mouse_position())
