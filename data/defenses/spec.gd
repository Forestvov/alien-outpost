extends Resource

enum Kind { GUN, MORTAR, CRYO, ARC, RAIL, FIRE, DISC, SNIPER, GRAVITY, ACID, ORBITAL, HIVE, BIO_GUN, QUANTUM }
@export var kind: Kind
@export var title: String
@export var description: String
@export var price: int
@export var distance: float
@export var interval: float
@export var power: int
@export var splash := 0.0
@export var chill := 0.0
@export var tint: Color
