class_name Commander
extends Node2D

const CardInfo = preload("res://Cards/CardInfo.gd")
const CardEnum = preload("res://Cards/CardEnum.gd")
const CardNode = preload("res://Cards/Card.tscn")

@export var commanderInfo : CommanderInfo
@export var body : MovementBody2D
@export var cardHud : CardHudContainer
@export var showHUD : bool = true

@export_category("Hitbox")
#Layer and Mask id magic number
@export_flags_2d_physics var layerHitbox : int = 1 << (4 - 1)
@export_flags_2d_physics var maskHitbox : int = 1 << (1 - 1) | 1 << (6 - 1) | 1 << (9 - 1)

##HUD part
@onready var HUD : MarginContainer = $HUD
@onready var energyBar : ProgressBar = $HUD/EnergyBar
@onready var labelEnergy : RichTextLabel = $HUD/LabelEnergy

##All HUD's parts
var deck : Deck
var hand : Hand
var graveyard : Graveyard
var weapon : Weapon : set = setWeapon
var dash : Dash : set = setDash

var getDirDash : Callable
var getDirAttack : Callable

## TODO mettre le son "NEVER GIVE UP ! " en son de mort 

func _ready():
	deck = cardHud.deck
	hand = cardHud.hand
	graveyard = cardHud.graveyard
	deck.noMoreDraw.connect(refillDeck)
	##HUD part
	HUD.visible = showHUD
	energyBar.max_value = commanderInfo.maxEnergy
	labelEnergy.text = "[center]%.2f/%.0f[/center]" % [commanderInfo.currentEnergy, commanderInfo.maxEnergy]
	commanderInfo.energyChanged.connect(onEnergyChanged)
	commanderInfo.maxEnergyChanged.connect(onMaxEnergyChanged)

func _process(delta: float) -> void:
	commanderInfo.setEnergy(commanderInfo.currentEnergy + commanderInfo.energyRegen * delta)

func setupCardEnvironment() -> void:
	while (hand.getNbCardInHand() < commanderInfo.nbCardStartingHand && hand.getNbCardInHand() < commanderInfo.handSizeLimit && deck.cardPile.get_child_count() > 0):
		drawCard()

func moveCard(card : Card, to : CardEnum.CardZone) -> void:
	card.hotkeyCard = ""
	match to:
		CardEnum.CardZone.Deck:
			deck.sendToDeck(card)
		CardEnum.CardZone.Graveyard:
			graveyard.sendToGraveyard(card)
		CardEnum.CardZone.Hand:
			hand.sendCardToHand(card)

func createCard(idCard : int, to : CardEnum.CardZone) -> void:
	var infoCard : CardInfo = CardCollection.getCardById(idCard)
	var nCard = CardNode.instantiate()
	nCard.init(self, infoCard)
	nCard.resolved.connect(cardAfterResolve.bind(nCard))
	nCard.setCardZone(to)

func fillDeck(startingDeck : Dictionary[int,int]) -> void:
	if startingDeck.is_empty():
		push_warning("No cards in starter deck")
		return
	for keyCard in startingDeck:
		for i in range(0, startingDeck[keyCard]):
			createCard(keyCard, CardEnum.CardZone.Deck)
	deck.shuffle()

func castSlotCard(idSlot : int):
	hand.castSlotCard(idSlot)

func castHandCard(idCard : int):
	hand.castHandCard(idCard)

func cardAfterResolve(card : Card):
	card.setCardZone(CardEnum.CardZone.Graveyard)
	hand.fillSlotCard()
	drawCard()

func refillDeck() -> void:
	var nbCard : int = graveyard.emptyGraveyard(CardEnum.CardZone.Deck)
	if nbCard == 0:
		##TODO make something in this case
		return
	deck.shuffle()
	drawCard()

func drawCard() -> void:
	if hand.getNbCardInHand() < commanderInfo.handSizeLimit && deck.cardPile:
		deck.drawCard()

func setWeapon(nWeapon: Weapon) -> void:
	weapon = nWeapon

func setDash(nDash: Dash) -> void:
	dash = nDash

func onEnergyChanged() -> void:
	energyBar.value = commanderInfo.currentEnergy
	labelEnergy.text = "[center]%.2f/%.0f[/center]" % [commanderInfo.currentEnergy, commanderInfo.maxEnergy]

func onMaxEnergyChanged() -> void:
	energyBar.max_value = commanderInfo.maxEnergy
	labelEnergy.text = "[center]%.2f/%.0f[/center]" % [commanderInfo.currentEnergy, commanderInfo.maxEnergy]
	
