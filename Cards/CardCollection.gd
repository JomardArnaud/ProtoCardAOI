extends Node

const CardEnum = preload("res://Cards/CardEnum.gd")
const CardInfo = preload("res://Cards/CardInfo.gd")

const listNameCard : Array[String] = [
	"Ida's Wind",
	"Wind Rises",
	"Blank Attack",
	"Blank Defense",
	"Blank Gear"
]

func getCardIdByName(nameCard : String) -> int:
	var idCard = listNameCard.find(nameCard)
	if idCard == -1:
		printerr("the name \"%s\" isn't find in card collection" %nameCard)
	return idCard

func createAbility(infoAbility : CardAbilityInfo) -> CardAbilityNode:
	return infoAbility.createNode()

var collection : Dictionary[int, CardInfo] = {
	0: CardInfo.new(listNameCard[0], 0, CardEnum.CardType.ATTACK, {0: CardAbilityInfo.new("SkillShot", {"damage": 10, "speed": 2000, "projectileName": "BasicProjectile"})}),
	1: CardInfo.new(listNameCard[1], 1, CardEnum.CardType.DEFENSE, {0: CardAbilityInfo.new("Dash", {"duration": 0.12, "power" : 3500})}),
	2: CardInfo.new(listNameCard[2], 1, CardEnum.CardType.ATTACK, {0: CardAbilityInfo.new("Blank")}),
	3: CardInfo.new(listNameCard[3], 1, CardEnum.CardType.DEFENSE, {0: CardAbilityInfo.new("Blank")}),
	4: CardInfo.new(listNameCard[4], 1, CardEnum.CardType.GEAR, {0: CardAbilityInfo.new("Blank")}),
} : get = getCollection
	#1:  | Wind(1)"), ##TODO Counter 
	###TODO implemente keyword and X() synthax, AutoCast X _ (Card with AutoCast can't be send to SlotHand,   
	#5: CardInfo.new('IchiNoKata attack', 1, CardEnum.CardType.ATTACK, "FreeCost DEFENSE | DEFENSEShot X(DEFENSEVelocity)"),
	#6: CardInfo.new('Hanabi attack', 0, CardEnum.CardType.ATTACK, "AutoCast  |  "),
	#7: CardInfo.new('Negation Will', 0, CardEnum.CardType.GEAR, "Negate Rectangle") # (Counter All) # Counter = Cancel X all effect from the last X type of card(can be all type)resolved within a time limit of 0.5 sec
	#8: CardInfo.new("Ezmo's tribute", 3, CardEnum.CardType.GEAR, "Instanciate a CopyProjectilTurret for 12 sec"
	#9: CardInfo.new("Gnawing Wind", 3, CardEmum.CardType.GEAR, "Waepon Gain WindDot 8sec"
	#10: CardInfo.new("Spore Slug", 2, CardEnum.CardType.ATTACK, "Projectile OnHit: proliferate WindDot"
	#11: CardInfo.new("Call from the north", 1, CardEnum.CardType.DEFENSE, "Projectile Circle OnHit: Link, gain X shild per 0.5 for 5 sec, 10X nb windDot on the linked target"
	## AOE short 
	#12: CardInfo.new("Windwill", 2, CardEnum.CardType.ATTACK, "Projectile AOE
	#13: CardInfo.new("Trial of the Weak", 4, CardEnum.ATTACK, "Projectile Fragementation(4, north,south, east, west) Homing 
	##SelfProjectile, projectile who dont have speed or direction and his center is the center of the caster
	#14: CardInfo.new("Gale Waltz", 3, CardEnum.ATTACK, "SelfProjectile Circle -> DoubleDash SelfStun 1 Explosion Circle
	#15: CardInfo.new("Overload Storm, 2, CardEnum.GEAR, "For 3sec Buff Mult 2 energy gain, All 1 overEnergy gain 1 counter CWind")
	#16: CardInfo.new("Flowing Mind, CardEnum.GEAR, Weapon Buff Mult 1.5 fireRate, bulletSpeed, WindDot tickRate faster, Gain BulletHoming
	
	
func _init() -> void:
	fillCollection()

func getCollection():
	return collection

func getCardById(idCard: int):
	if !collection.has(idCard):
		printerr("the id card isn't in the scope")
		return collection[0]
	return collection[idCard]
	
func fillCollection():
	print("Waiting collection to finishing collecting ...")
	print("Collection has finished")
