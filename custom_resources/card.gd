class_name Card
extends Resource

enum Type {ATTACK, SKILL, POWER}
enum Rarity {COMMON, UNCOMMON, RARE}
enum Target {SELF, SINGLE_ENEMY, ALL_ENEMIES, EVERYONE, ALIADO_CARTA_DROPEADA, ENEMIGOS_ZONA_DROPEADA}
enum Propietario { ARRIBA, ABAJO }


const RARITY_COLORS := {
	Card.Rarity.COMMON: Color.GRAY,
	Card.Rarity.UNCOMMON: Color.CORNFLOWER_BLUE,
	Card.Rarity.RARE: Color.GOLD,
}
const TYPE_STYLES := {
	Card.Type.ATTACK: preload("res://art/marco_attack.png"),
	Card.Type.SKILL: preload("res://art/marco_skill.png"),
	Card.Type.POWER: preload("res://art/marco_power.png"),
}

@export_group("Card Attributes")
@export var id: int
@export var name: String
@export var type: Type
@export var rarity: Rarity
@export var target: Target
@export var cost: int
@export var costeExtra: int
@export var dueno: Propietario = Propietario.ARRIBA
@export var exhausts: bool = false

@export_group("Card Visuals")
@export var icon: Texture
@export_multiline var tooltip_text: String
@export var sound: AudioStream

var propietario: Player = null
var aliado_ayudado: Player = null


var es_ayuda: bool:
	get:
		return is_instance_valid(aliado_ayudado)


func is_single_targeted() -> bool:
	return target == Target.SINGLE_ENEMY


func _get_targets(targets: Array[Node]) -> Array[Node]:
	if not targets:
		return []
		
	var tree := targets[0].get_tree()
	
	match target:
		Target.SELF:
			return tree.get_nodes_in_group("player")
		Target.ALL_ENEMIES:
			print(tree.get_nodes_in_group("enemies"))
			return tree.get_nodes_in_group("enemies")
		Target.ALIADO_CARTA_DROPEADA:
			
			return targets
		Target.ENEMIGOS_ZONA_DROPEADA:
			var enemies=tree.get_nodes_in_group("enemies")
			var enemies_in_a:Array[Node]=[]
			var enemies_in_b:Array[Node]=[]
			for enemy in enemies:
				if enemy.esta_en_b:
					enemies_in_b.append(enemy)
					
				else:
					enemies_in_a.append(enemy)
					
			if targets[0].name == "CardDropAreaArriba":
				
				return enemies_in_b
			else:
				return enemies_in_a
			
		Target.EVERYONE:
			return tree.get_nodes_in_group("player") + tree.get_nodes_in_group("enemies")
		_:
			return []


func play(targets: Array[Node], char_stats: CharacterStats, modifiers: ModifierHandler, aliado: Player = null) -> bool:
	propietario = null
	aliado_ayudado = null
	var coste_total := cost + costeExtra
	

	if aliado != null:
		var batalla := aliado.get_parent() as Battle

		if batalla != null:
			propietario = batalla.jugador_por_propietario.get(dueno)

			if aliado == propietario:
				coste_total = cost
			elif propietario != null:
				aliado_ayudado = aliado

	if char_stats.mana < coste_total:
		propietario = null
		aliado_ayudado = null
		return false

	Events.card_played.emit(self)
	char_stats.mana -= coste_total
	var anterior := DamageEffect.origen_carta
	DamageEffect.origen_carta = aliado

	if is_single_targeted():
		apply_effects(targets, modifiers)
	else:
		apply_effects(_get_targets(targets), modifiers)
	DamageEffect.origen_carta = anterior
	return true


func apply_effects(_targets: Array[Node], _modifiers: ModifierHandler) -> void:
	pass


func get_default_tooltip() -> String:
	return tooltip_text


func get_updated_tooltip(_player_modifiers: ModifierHandler, _enemy_modifiers: ModifierHandler) -> String:
	return tooltip_text
	
