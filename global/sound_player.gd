extends Node

const game_music = preload("res://music/Battle.wav")
const main_menu_music = preload("res://music/Main_menu.mp3")
const hover_effect = preload("res://music/hover_05.wav")
const confirm_effect = preload("res://music/confirm_03.wav")
const hover_card_effect = preload("res://music/hover_card.wav")
const reward_effect = preload("res://music/reward_01.wav")
const purchase_effect = preload("res://music/purchase_mini_1.wav")

func play(audio: AudioStream, single=false) -> void:
	if not audio:
		return
	
	if single:
		stop()

	for player: AudioStreamPlayer in get_children():
		if not player.playing:
			if audio == game_music:
				player.volume_db = -5
			else:
				player.volume_db = 5
			player.stream = audio
			player.play()
			break

func play_game_music():
	play(game_music, true)

func play_main_menu_music():
	play(main_menu_music, true)

func play_hover_effect():
	play(hover_effect)

func play_confirm_effect():
	play(confirm_effect)

func play_hover_card_effect():
	play(hover_card_effect)

func play_reward_effect():
	play(reward_effect)

func play_purchase_effect():
	play(purchase_effect)

func stop() -> void:
	for player: AudioStreamPlayer in get_children():
		player.stop()
