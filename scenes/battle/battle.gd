class_name Battle
extends Node2D

@export var battle_stats: BattleStats
@export var char_stats: CharacterStats
var char_stats_arriba: CharacterStats
@export var music: AudioStream
@export var relics: RelicHandler

@onready var battle_ui: BattleUI = $BattleUI
@onready var player_handler: PlayerHandler = $PlayerHandler
@onready var enemy_handler: EnemyHandler = $EnemyHandler
@onready var player: Player = $Player
@onready var jugador_por_propietario := {
	Card.Propietario.ARRIBA: $Player2,
	Card.Propietario.ABAJO: $Player,
}
var num_changes: int
var num_changes_per_turn: int =0
var ayudas_por_turno: int
var energia_gastada_ayudar: int

func _ready() -> void:
	enemy_handler.child_order_changed.connect(_on_enemies_child_order_changed)
	Events.enemy_turn_ended.connect(_on_enemy_turn_ended)
	
	Events.player_turn_ended.connect(player_handler.end_turn)
	Events.player_hand_discarded.connect(enemy_handler.start_turn)
	Events.player_died.connect(_on_player_died)
	Events.cambiar_enemigo.connect(cambiar_enemigo)
	Events.card_played.connect(_on_card_played)


func start_battle() -> void:
	char_stats_arriba.block = 0
	get_tree().paused = false
	MusicPlayer.play(music, true)
	
	battle_ui.char_stats = char_stats
	$Player2.stats = char_stats_arriba
	player.stats = char_stats
	player_handler.relics = relics
	enemy_handler.setup_enemies(battle_stats)
	enemy_handler.reset_enemy_actions()
	
	relics.relics_activated.connect(_on_relics_activated)
	relics.activate_relics_by_type(Relic.Type.START_OF_COMBAT)


func _on_enemies_child_order_changed() -> void:
	if enemy_handler.get_child_count() == 0 and is_instance_valid(relics):
		relics.activate_relics_by_type(Relic.Type.END_OF_COMBAT)

func cambiar_enemigo(enemigo: Enemy) -> void:
	var destino: Marker2D = $PosicionEnemigoB
	if enemigo.esta_en_b:
		destino = $PosicionEnemigoA

	enemigo.global_position = destino.global_position + enemigo.posicion_inicial
	enemigo.esta_en_b = not enemigo.esta_en_b
	enemigo.num_changes+=1
	if player.status_handler._has_status("Daño_por_cambio"):
		var modifier: Modifier.Type
		enemigo.take_damage(4, modifier,true)
	cambiar_objetivo_enemigo(enemigo)

func cambiar_objetivo_enemigo(enemigo: Enemy) -> void:
	num_changes += 1
	num_changes_per_turn +=1
	if enemigo.esta_en_b:
		enemigo.enemy_action_picker.target = $Player2
	else:
		enemigo.enemy_action_picker.target = $Player
	
	enemigo.update_intent()

func _on_card_played(carta: Card) -> void:
	if carta.es_ayuda:
		ayudas_por_turno += 1
		energia_gastada_ayudar += carta.costeExtra

func _on_enemy_turn_ended() -> void:
	char_stats_arriba.block = 0
	player_handler.start_turn()
	num_changes_per_turn=0
	ayudas_por_turno = 0
	energia_gastada_ayudar = 0
	enemy_handler.reset_enemy_actions()


func _on_player_died() -> void:
	Events.battle_over_screen_requested.emit("Game Over!", BattleOverPanel.Type.LOSE)
	SaveGame.delete_data()


func _on_relics_activated(type: Relic.Type) -> void:
	match type:
		Relic.Type.START_OF_COMBAT:
			player_handler.start_battle(char_stats)
			battle_ui.initialize_card_pile_ui()
		Relic.Type.END_OF_COMBAT:
			Events.battle_over_screen_requested.emit("Victorious!", BattleOverPanel.Type.WIN)
