extends Control

const UI := preload("res://ui/palette.gd")
const Book := preload("res://data/expedition/blueprints.gd")
const Stats := preload("res://expedition/statistics.gd")
var header: Label
var summary: Label
var journal: Label
var switch_history: Button
var outcomes := ""
var inheritance := ""
var records: Label
var bars: Array[ColorRect] = []
var titles: Array[Label] = []


func _ready() -> void:
    size = Vector2(1280,720)
    header = UI.label(self,Rect2(102,66,890,42),"",24,UI.GOLD)
    UI.button(self,Rect2(1007,66,165,44),"Назад   [Esc]",UI.PAPER,hide)
    summary = UI.label(self,Rect2(102,125,1090,78),"",18,UI.PAPER)
    UI.label(self,Rect2(102,211,445,34),"СРЕДНИЙ УРОН / С   •   ЦИКЛ",16,UI.MINT)
    UI.label(self,Rect2(618,211,550,34),"ЖУРНАЛ ПРЕСТИЖЕЙ",16,UI.MINT)
    switch_history = UI.button(self,Rect2(961,204,205,36),"",UI.MINT,_toggle_history)
    journal = UI.label(self,Rect2(618,249,575,147),"",16,UI.PAPER)
    records = UI.label(self,Rect2(618,399,555,240),"",16,UI.PAPER)
    for label: Label in [journal,records]:
        label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
    for i in 12:
        var bar := ColorRect.new()
        add_child(bar)
        bars.append(bar)
        bar.position = Vector2(102,247+i*32)
        bar.color = Color("acff622b")
        titles.append(UI.label(self,Rect2(109,247+i*32,468,29),"",16,UI.PAPER))
    hide()


func _time(seconds: float) -> String:
    return "%02d:%02d:%02d" % [int(seconds/3600),int(seconds/60)%60,int(seconds)%60]


func open(stats: Stats, state: Stats.State, arena: Stats.Arena, wave: int, rank: int) -> void:
    var duration := maxf(state.elapsed,0.01)
    header.text = tr("БОРТОВОЙ ЖУРНАЛ    /    ПРЕСТИЖ  %d    /    ВОЛНЫ  %d из 3") % [rank,wave]
    summary.text = tr("Цикл  %s      Лом  %d      Убито  %d      Урон/с  %.1f      Убийств/мин  %.1f      Лом/мин  %.1f\nВсего  %s      Лом  %d      Убито  %d      Пик врагов  %d      Волн пройдено  %d") % [
        _time(duration),state.earned,state.total_kills,arena.total_damage/duration,stats.kills,stats.revenue,
        _time(stats.prior_seconds+duration),stats.prior_scrap+state.earned,stats.prior_kills+state.total_kills,stats.peak,rank*3+wave]
    var high := maxi(1,arena.pad_damage.max())
    for i in 12:
        var tower := arena.defenses.slots[i]
        titles[i].text = "%02d    %s    •    %.2f" % [i+1, tr(tower.title()) if tower else "—", arena.pad_damage[i]/duration]
        bars[i].size = Vector2(458.0*arena.pad_damage[i]/high,28)
    outcomes = tr("Запись появится после первого престижа.") if stats.history.is_empty() else ""
    var book := Book.new()
    var transfers := PackedStringArray()
    for i in stats.history.size():
        var row := stats.history[i]
        var names := PackedStringArray()
        for key: String in ["technology","blueprint"]:
            var id: String = row.get(key,"")
            if id:
                names.append(tr(book.plans[id].title))
        var carry := " + ".join(names) if names else tr("Без переноса")
        transfers.append(tr("П%d   •   %s") % [i+1,carry])
        outcomes += tr("П%d   •   %s   •   %d целей   •   %d лома   •   +%d ядер\n") % [i+1,_time(row.seconds),row.kills,row.scrap,row.cores]
    records.text = tr("ИЗУЧЕННЫЕ ВИДЫ\n%s\n\nДОСТИЖЕНИЯ\n%s") % [_list(stats.species),_list(stats.achievements)]
    inheritance = "\n".join(transfers)
    switch_history.visible = not transfers.is_empty()
    switch_history.text = tr("Наследие")
    journal.text = outcomes
    show()


func _list(values: Array[String]) -> String:
    var items := PackedStringArray()
    for value in values:
        items.append(tr(value))
    return ", ".join(items)


func _toggle_history() -> void:
    var show_carry := journal.text == outcomes
    journal.text = inheritance if show_carry else outcomes
    switch_history.text = tr("Итоги циклов") if show_carry else tr("Наследие")


func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("0f0923dd"))
    draw_style_box(UI.panel(UI.INK,UI.MINT,20),Rect2(67,40,1146,624))
