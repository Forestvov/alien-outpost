extends RefCounted

# Primary path and position in chart cells. Secondary requirements live in the catalog.
const PATHS := {
    "pace":["",-1,0], "salvage":["",-1,1],
    "runner":["",2,0], "cannon":["",0,-1], "plating":["",0,1],

    "group":["pace",-2,0], "limit":["pace",-2,-1],
    "bulk":["group",-3,0], "elite":["bulk",-4,-1],
    "instability":["bulk",-4,0], "bounty_pay":["elite",-5,-1],
    "crawler":["",1,1], "crawler_hp":["crawler",2,2], "crawler_pay":["crawler",1,2],

    "crawler_pack":["crawler_hp",2,3], "runner_pack":["runner_pay",4,1],
    "shell_pack":["shell_hp",5,-1], "medic_pack":["medic_pay",5,2],
    "brood_pack":["brood_pay",6,-3], "spitter_pack":["spitter_pay",2,-4],
    "blink_pack":["blink_hp",5,-5],

    "runner_hp":["runner",3,0], "runner_pay":["runner",3,1],
    "sprout":["runner_hp",4,0], "culture":["runner",2,1],
    "bonus":["runner",2,-1], "medic":["culture",3,2],
    "medic_hp":["medic",3,3], "medic_pay":["medic",4,2],
    "rare":["medic",4,4], "toxin":["medic",4,3],
    "spores":["toxin",5,4], "leech":["medic",3,4],

    "shell":["runner",3,-1], "shell_hp":["shell",4,-1],
    "geode":["shell_hp",5,0], "shell_pay":["shell",2,-2],
    "brood":["shell",4,-2], "brood_hp":["brood",5,-2],
    "brood_pay":["brood",5,-3], "mill":["brood",4,-3],
    "recycle":["mill",5,-4], "rail":["brood",6,-1], "disc":["rail",7,-1],
    "spitter":["shell",3,-2], "spitter_hp":["spitter",3,-3],
    "beacon":["spitter_hp",4,-4], "spitter_pay":["spitter",2,-3],
    "coil":["spitter",3,-4], "orbit_link":["coil",2,-5],
    "blink":["coil",3,-5], "blink_hp":["blink",4,-5], "blink_pay":["blink",3,-6],

    "yield":["salvage",-2,1], "double":["yield",-3,1],
    "magnetism":["salvage",-2,2], "collector":["magnetism",-3,3],
    "chainpay":["magnetism",-2,3], "trade":["yield",-3,2],
    "bot":["trade",-4,2], "factory":["bot",-5,3],
    "wing":["bot",-4,3], "pack":["trade",-5,2],

    "drive":["cannon",-1,-2], "keen":["drive",-2,-3],
    "lethal":["keen",-3,-4], "fork":["cannon",1,-2.5],
    "blast":["fork",1,-3.5], "salvo":["blast",1,-4.5],
    "scope":["cannon",0,-2], "hunt":["scope",0,-3],
    "pierce":["scope",-1,-3], "bank":["pierce",-1,-4],
    "scatter":["drive",-2,-2],
    "mortar":["cannon",-1,-1], "cryo":["cannon",1,-1.5],
    "fire":["hunt",0,-4], "arc":["runner",1,-0.5],
    "sniper":["scatter",-3,-3],

    "shield":["plating",0,2], "recharge":["shield",-1,3],
    "mirror":["shield",-1,4], "repair_drone":["shield",0,4],
    "slots":["plating",-1,2], "pulse":["plating",0.5,2.95],
    "icewave":["pulse",2,4], "nova":["pulse",1,4],
    "charge":["icewave",2,5], "auto":["charge",3,5],

    "gravity":["pierce",-2,-5],
    "acid":["medic_pay",5,3],
    "orbital":["orbit_link",1,-6],
    "hive":["wing",-5,4],
    "bio_gun":["acid",6,3],
    "quantum":["blink",2,-6],

    "broker":["forge",2.5,-1.7], "mint":["broker",3.7,-1.7],
    "socket":["reactor_gun",-1.3,1.65], "flux":["socket",-2.6,1.65],
    "graft":["forge",2.5,1.8], "incubator":["graft",3.7,1.8],
    "foundry":["cargo_hold",-2.5,0.82], "fabricator":["foundry",-3.7,0.82],
    "fusion":["reactor_gun",0,2.5], "cascade":["fusion",1.3,2.8],
    "forge":["",1.3,0], "resonance":["",0,-1.3], "cargo_hold":["",-1.3,0],
    "reactor_gun":["",0,1.3], "engine":["reactor_gun",1.3,1.65],
    "dock":["cargo_hold",-2.6,-0.35], "collector_core":["forge",2.6,0.65],
    "bounty_core":["forge",2.6,-0.65], "lifeline":["dock",-2.6,-1.55]
}


static func parent(id: String) -> String:
    return PATHS[id][0]


static func point(id: String) -> Vector2:
    var row: Array = PATHS[id]
    return Vector2(row[1] * 142, row[2] * 138)
