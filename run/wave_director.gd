extends RefCounted

const Spec := preload("res://data/enemies/spec.gd")
const CRAWLER := preload("res://data/enemies/crawler.tres")
const RUNNER := preload("res://data/enemies/runner.tres")
const SHELL := preload("res://data/enemies/shell.tres")
const BOSS := preload("res://data/enemies/boss.tres")
const SORTER := preload("res://data/enemies/sorter.tres")
const INSPECTOR := preload("res://data/enemies/inspector.tres")
const BOSSES := [BOSS, SORTER, INSPECTOR]
const BOSS_PERIOD := 5

var index := 0


static func chief(wave: int) -> Spec:
    return BOSSES[(int(wave / BOSS_PERIOD) - 1) % BOSSES.size()]


func next_enemy(wave: int) -> Spec:
    index += 1
    if index == 1 and wave % BOSS_PERIOD == 0:
        return chief(wave)
    if index == 1 and wave % BOSS_PERIOD == 3:
        return SHELL
    if wave >= 3 and index % 4 == 0:
        return SHELL
    if wave >= 2 and index % 3 == 0:
        return RUNNER
    return CRAWLER


func interval(wave: int) -> float:
    return maxf(0.28, 1.28 * pow(0.82, wave - 1))
