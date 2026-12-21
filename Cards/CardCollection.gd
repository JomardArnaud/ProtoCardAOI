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
	0: CardInfo.new(listNameCard[0], 0, CardEnum.CardType.ATTACK, 
		{0: CardAbilityInfo.new("SkillShot", {"damage": 10, "speed": 2000, "projectileName": "BasicProjectile"}), 
		 1: CardAbilityInfo.new("PutCounter", {"counterName": "CWind"})
		}),
	1: CardInfo.new(listNameCard[1], 1, CardEnum.CardType.DEFENSE, {0: CardAbilityInfo.new("Dash", {"duration": 0.12, "power" : 3500})}),
	2: CardInfo.new(listNameCard[2], 1, CardEnum.CardType.ATTACK, {0: CardAbilityInfo.new("SkillShot", {"damage": 100, "speed": 2000, "projectileName": "BasicProjectile"})}),
	3: CardInfo.new(listNameCard[3], 1, CardEnum.CardType.DEFENSE, {0: CardAbilityInfo.new("Blank")}),
	4: CardInfo.new(listNameCard[4], 1, CardEnum.CardType.GEAR, {0: CardAbilityInfo.new("Blank")}),
} : get = getCollection
	#1:  | Wind(1)"), ##TODO Counter 
	###TODO implemente keyword and X() synthax, AutoCast X _ (Card with AutoCast can't be send to SlotHand,   
	#5: CardInfo.new('IchiNoKata attack', 1, CardEnum.CardType.ATTACK, "FreeCost DEFENSE | DEFENSEShot X(DEFENSEVelocity)"),
	#6: CardInfo.new('Hanabi attack', 0, CardEnum.CardType.ATTACK, "AutoCast  |  "),
	#7: CardInfo.new('Negation Will', 0, CardEnum.CardType.GEAR, "Negate Rectangle") # (Counter All) # Counter = Cancel X all effect from the last X type of card(can be all type)resolved within a time limit of 0.5 sec
	#8: CardInfo.new("Ezmo's tribute", 3, CardEnum.CardType.GEAR, "Instanciate a CopyProjectilTurret with 12 duration Counter"
	#9: CardInfo.new("Gnawing Wind", 3, CardEnum.CardType.GEAR, "Weapon Gain WindDot 8sec"
	#10: CardInfo.new("Spore Slug", 2, CardEnum.CardType.ATTACK, "Projectile OnHit: proliferate WindDot"
	#11: CardInfo.new("Call from the north", 1, CardEnum.CardType.DEFENSE, "Projectile Circle OnHit: Link, gain X shild per 0.5 for 5 sec, 10X nb windDot on the linked target"
	## AOE short 
	#12: CardInfo.new("Windmill", 2, CardEnum.CardType.ATTACK, "Projectile AOE
	#13: CardInfo.new("Trial of the Weak", 4, CardEnum.ATTACK, "Projectile Fragementation(4, north,south, east, west) Homing 
	##SelfProjectile, projectile who dont have speed or direction and his center is the center of the caster
	#14: CardInfo.new("Gale Waltz", 3, CardEnum.ATTACK, "SelfProjectile Circle -> DoubleDash SelfStun 1 Explosion Circle
	#15: CardInfo.new("Overload Storm", 2, CardEnum.GEAR, "For 3sec Buff Mult 2 energy gain, All 1 overEnergy gain 1 counter CWind")
	#16: CardInfo.new("Flowing Mind", 2, CardEnum.GEAR, Weapon Buff Mult 1.5 fireRate, bulletSpeed, WindDot tickRate faster, Gain BulletHoming
	#17: CardInfo.new("Wind Eye", 2, CardEnum.ATTACK, SelfProjectile AOE Circle Tick 0,3 OnHit put WindDot on target)  
	#18: CardInfo.new("Tempest Arrow, 1, CardEnum.DEFENSE, AreaCheck Circle OnHit Dash Duration 0.3 4000
	#19: CardInfo.new("4 path for the weak", Instantiate 4 CircleArea with health bar , if the 4 circleArea didn't get destroyed by the end of the 10 sec timer caster gain X (nb left circle) buff (speed, bulletDamage, bulletSpeed)
	#20: CardInfo.new("Swarming Wind", 1 "Proliferate Buff, Skillshot square OnHit Proliferate Target Debuff"
	#21: CardInfo.new("2 4 1", 1, CardEnum.GEAR, "Duplicate next card caster play") in case of intansciate put the rest in queue using left click to place 
	#22: CardInfo.new("Coast to Cost", 1, CardEnum.GEAR, "SkillShot Onhit if target.WindDot > 5 reduce all card hand by 1" 
	#23: CardInfo.new("Gale Cannon", 4, CardEnum.GEAR, "Permanent Weapon Gain Trigger(Each time Weapon's holder cast a attack) next bullet Gain WindDot")
	#24: CardInfo.new("Jimmy's sun", 3, CardEnum.ATTACK, "SkillShot in eight direction huge Circle"
	#25: CardInfo.new("Ida's lullaby", 3, CardEnum.GEAR, "Put all GEAR card from graveyard and reduce GEAR cost hand card by 1 | Buff X0.05 
	#26: CardInfo.new("Square Loop Root", 3, CardEnum.GEAR, "exhaust | "Instanciate Turret with 5 durationCounter | Trigger(Each time a counter is put on a ennemy target) proliferate all caster Gear Instance | When total of durationCounter % 3 = fire a circle with WindDot | When total of durationCounter % 5 = proliferate all counter on caster | When total of durationCounter > 25 for the first time put 1 Square Loop Root in hand of the caster) 
	#27: CardInfo.new("Life Turbines", 1, CardEnum.DEFENSE, "Put counter on Caster with 8 durationCounter, counter effect = weapon bullet gain OnHit DotHeal(heal X (nb counter DOT on the target) )
	#28: CardInfo.new("Healing Popo" 2, CardEnum.Defense,"Exhaust | Heal X 25% max hp | put counter Regen duration 5 sec Heal X 2% max hp)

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
