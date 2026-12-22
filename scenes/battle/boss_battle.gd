extends Battle

func cambiar_enemigo(enemigo: Enemy) -> void:
	enemigo.esta_en_b = not enemigo.esta_en_b
	enemigo.sprite_2d.flip_h = enemigo.esta_en_b
	enemigo.num_changes += 1
	cambiar_objetivo_enemigo(enemigo)
