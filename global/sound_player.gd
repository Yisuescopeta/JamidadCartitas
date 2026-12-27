extends Node

const game_music = preload("res://music/Battle.wav")
const main_menu_music = preload("res://music/Main_menu.mp3")

func play(audio: AudioStream, single=false) -> void:
	if not audio:
		return
	
	if single:
		stop()

	for player: AudioStreamPlayer in get_children():
		if not player.playing:
			player.stream = audio
			player.play()
			break

func play_game_music():
	play(game_music, true)

func play_main_menu_music():
	play(main_menu_music, true)

func stop() -> void:
	for player: AudioStreamPlayer in get_children():
		player.stop()
