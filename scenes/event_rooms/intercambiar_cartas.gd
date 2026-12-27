extends EventRoom

const BATTLE_REWARD_SCENE := preload("res://scenes/battle_reward/battle_reward.tscn")
@onready var arriba_button: Button = %ArribaButton
@onready var abajo_button: Button = %AbajoButton
@onready var skip_button: EventRoomButton = %SkipButton
@onready var card_pile_view: CardPileView = %CardPileView
@onready var opciones: VBoxContainer = $VBoxContainer

var propietario_seleccionado: Card.Propietario

func _ready() -> void:
	arriba_button.pressed.connect(_seleccionar_personaje.bind(Card.Propietario.ARRIBA))

	abajo_button.pressed.connect(_seleccionar_personaje.bind(Card.Propietario.ABAJO))

	card_pile_view.card_selected.connect(_on_card_selected)
	card_pile_view.selection_cancelled.connect(_on_selection_cancelled)

	card_pile_view.hide()
	
	
func setup() -> void:
	var deck := character_stats.deck

	arriba_button.disabled = deck.get_cards_by_owner(Card.Propietario.ARRIBA).is_empty()

	abajo_button.disabled = deck.get_cards_by_owner(Card.Propietario.ABAJO).is_empty()

	skip_button.visible = arriba_button.disabled and abajo_button.disabled

func _seleccionar_personaje(propietario: Card.Propietario) -> void:
	propietario_seleccionado = propietario

	var cartas := character_stats.deck.get_cards_by_owner(propietario)

	opciones.hide()

	card_pile_view.show_selection_view("Elige una carta",cartas)

func _on_card_selected(card: Card) -> void:
	var beneficiario: Card.Propietario
	var lista_recompensas: CardPile

	if propietario_seleccionado == Card.Propietario.ARRIBA:
		beneficiario = Card.Propietario.ABAJO
		lista_recompensas = character_stats.draftable_cardsAbajo
	else:
		beneficiario = Card.Propietario.ARRIBA
		lista_recompensas = character_stats.draftable_cardsArriba

	if not lista_recompensas or lista_recompensas.empty():
		opciones.show()
		skip_button.show()
		return

	if not character_stats.deck.remove_card(card):
		opciones.show()
		return

	_mostrar_recompensa(lista_recompensas, beneficiario)

func _mostrar_recompensa(lista: CardPile, propietario: Card.Propietario) -> void:
	var recompensa := BATTLE_REWARD_SCENE.instantiate() as BattleReward

	recompensa.run_stats = run_stats
	recompensa.character_stats = character_stats

	add_child(recompensa)

	recompensa.add_card_reward(lista, propietario)

func _on_selection_cancelled() -> void:
	opciones.show()


func _on_mouse_entered() -> void:
	pass # Replace with function body.
