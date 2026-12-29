extends Panel

const UI := preload("res://ui/palette.gd")
const Arena := preload("res://world/arena.gd")
const Run := preload("res://run/run_state.gd")
const Research := preload("res://progression/research.gd")
signal retry
signal research_requested
var headline: Label
var record: Label
var payout: Label
var highlight: Label
var rows: Array[Label] = []
var values: Array[Label] = []
var bars: Array[ColorRect] = []


func _ready() -> void:
    position = Vector2(200, 71)
    size = Vector2(880, 587)
    add_theme_stylebox_override("panel", UI.panel(UI.INK, Color("ff7897"), 18))
    UI.label(self, Rect2(32, 12, 405, 44), "КОРАБЛЬ ПОТЕРЯН", 27, Color("ff7897"))
    UI.label(self, Rect2(357, 12, 510, 44), "Посылки съедены. Штраф за парковку остаётся в силе.", 16, UI.PAPER)
    headline = UI.label(self, Rect2(32, 56, 846, 42), "", 19, UI.GOLD)
    record = UI.label(self, Rect2(32, 96, 846, 28), "", 16, UI.MINT)
    UI.label(self, Rect2(32, 134, 400, 34), "УРОН ПО ПЛОЩАДКАМ", 17, UI.PAPER)
    UI.label(self, Rect2(462, 134, 400, 34), "СИНЕРГИИ И ПОДДЕРЖКА", 17, UI.PAPER)
    for i in 18:
        var x := 32 if i < 12 else 462
        var y := 171 + i % 12 * 25
        var track := ColorRect.new()
        add_child(track)
        track.position = Vector2(x, y)
        track.size = Vector2(390, 22)
        track.color = Color("352745")
        var bar := ColorRect.new()
        track.add_child(bar)
        bars.append(bar)
        rows.append(UI.label(self, Rect2(x + 7, y, 291, 22), "", 15, UI.PAPER))
        var label := UI.label(self, Rect2(x + 293, y, 90, 22), "", 15, UI.PAPER)
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        values.append(label)
    highlight = UI.label(self, Rect2(462, 330, 400, 84), "", 17, UI.GOLD)
    payout = UI.label(self, Rect2(462, 416, 400, 48), "", 17, UI.MINT)
    UI.button(self, Rect2(32, 499, 390, 54), "Исследования   [T]", UI.PAPER, research_requested.emit)
    UI.button(self, Rect2(462, 499, 390, 54), "Новый забег", UI.MINT, retry.emit)


func _row(i: int, title: String, damage: int, high: int, tint: Color) -> void:
    bars[i].size = Vector2(390.0 * damage / maxi(high, 1), 22)
    bars[i].color = Color(tint, 0.32)
    rows[i].text = title
    values[i].text = str(damage)


func present(state: Run, arena: Arena, data: Research, reward: int, saved: bool, records: Array[String]) -> void:
    var seconds := int(state.elapsed)
    headline.text = tr("%02d:%02d    •    Волна %d    •    Убито %d    •    Урон %d    •    Добыто лома %d") % [
        seconds / 60, seconds % 60, state.wave, state.total_kills, arena.total_damage, state.earned]
    record.text = tr("Рекорды   •   Волна %d    /    Убито %d    /    Урон %d") % [
        data.best_wave, data.best_kills, data.best_damage]
    var rest := arena.total_damage
    var high := 0
    var best := tr("Нет попаданий")
    for i in arena.pad_damage.size():
        rest -= arena.pad_damage[i]
        if arena.pad_damage[i] > high:
            high = arena.pad_damage[i]
            best = "#%d  %s" % [i + 1, arena.defenses.slots[i].title()]
    for amount in arena.synergies.totals:
        rest -= amount
    high = maxi(high, maxi(rest, arena.synergies.totals.max()))
    for i in 12:
        var tower := arena.defenses.slots[i]
        var title := tower.title() if tower else "—"
        _row(i, "%02d    %s" % [i + 1, title], arena.pad_damage[i], high, tower.tint() if tower else UI.MINT)
    for i in arena.synergies.totals.size():
        _row(12 + i, tr(arena.synergies.NAMES[i]), arena.synergies.totals[i], high, arena.synergies.COLORS[i])
    _row(17, tr("Корабль и прочий урон"), rest, high, UI.GOLD)
    highlight.text = tr("Лучшая башня   •   %s") % best
    if not records.is_empty():
        highlight.text += "\n" + tr("Новый рекорд   •   ") + ", ".join(records)
    payout.text = tr("Очки доступа   +%d") % reward if saved else tr("Не удалось сохранить результат")
    show()
