extends RefCounted

# A currency definition owns discovery, extraction research, persistence and display.
const TYPES := {
    "scrap": {"title":"Лом", "tint":"ffd464", "unlock":"", "extract":"salvage", "permanent":false},
    "bio": {"title":"Биомасса", "tint":"acff53", "unlock":"runner", "extract":"culture", "permanent":false},
    "shell": {"title":"Хитин", "tint":"89ddff", "unlock":"shell", "extract":"mill", "permanent":false},
    "ion": {"title":"Плазма", "tint":"e993ff", "unlock":"spitter", "extract":"coil", "permanent":false},
    "core": {"title":"Ядра", "tint":"5cffe2", "unlock":"prestige", "extract":"resonance", "permanent":true}
}
# Species keys map to independent rolls of [units, probability]. Young have their own table.
const DROPS := {
    "crawler": {"scrap":[5,1.0]},
    "runner": {"scrap":[6,1.0],"bio":[1,1.0]},
    "medic": {"scrap":[10,1.0],"bio":[3,1.0]},
    "shell": {"scrap":[9,1.0],"shell":[1,1.0],"bio":[1,0.3]},
    "brood": {"scrap":[11,1.0],"shell":[2,1.0],"bio":[2,0.6]},
    "spitter": {"scrap":[12,1.0],"ion":[1,1.0],"bio":[2,0.5]},
    "blink": {"scrap":[15,1.0],"ion":[2,1.0],"shell":[1,0.6]},
    "sprout": {"scrap":[45,1.0],"bio":[8,1.0]},
    "geode": {"scrap":[75,1.0],"shell":[7,1.0],"bio":[4,1.0]},
    "beacon": {"scrap":[110,1.0],"ion":[6,1.0],"shell":[5,1.0]},
    "boss": {"scrap":[65,1.0],"bio":[15,1.0],"shell":[8,1.0],"ion":[4,1.0]},
    "young": {"scrap":[2,1.0]}
}
const PRIMARY := {
    "runner":"bio", "medic":"bio", "shell":"shell", "brood":"shell", "spitter":"ion",
    "blink":"ion", "sprout":"bio", "geode":"shell", "beacon":"ion"
}
const RECOVERY := 8.0
const STREAK_EVERY := 5
const STREAK_BONUS := 8
const ELITE_BONUS := 6
const CAPTAIN_BONUS := 15
const ELITE_CONTRACT := 8
const BOSS_CONTRACT := 40
const CORE_BOUNTY := 150
const RANK_BONUS := 3
const BONUS_CHANCE := 0.06
const DOUBLE_CHANCE := 0.04
const PERCENT := 0.12
const MAGNET_RADIUS := 125
const MAGNET_STEP := 60
const STREAK_SECONDS := 2.5
const CORE_BASE := 4


static func format_cost(cost: Dictionary, visible: Dictionary = TYPES) -> String:
    var parts := PackedStringArray()
    for key: String in cost:
        if not visible.has(key):
            parts.append("???")
        else:
            parts.append("%s ×%d" % [TranslationServer.translate(TYPES[key].title),cost[key]])
    return "  +  ".join(parts)
