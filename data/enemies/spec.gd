extends Resource

enum Kind { CRAWLER, RUNNER, SHELL, BOSS, MEDIC, BROOD, SPITTER, BLINK }
enum BossForm { DIRECTOR, SORTER, INSPECTOR }
@export var variant: BossForm
@export var rare := false
@export var kind: Kind
@export var title: String
@export var drop_table := "crawler"
@export var health := 2
@export var pace := 1.0
@export var contact := 4
@export var armor := 0
@export var rush := false
