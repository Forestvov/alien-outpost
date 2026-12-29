extends Node

# Slots 1–8 follow the defense catalog. Each sound has a dedicated voice.
enum Cue { SHIP, GUN, MORTAR, CRYO, ARC, RAIL, FIRE, DISC, HARPOON, HIT, SPLAT, BLAST, SALVAGE, CRITICAL }
const CLIPS := ["ship", "gun", "mortar", "cryo", "arc", "rail", "fire", "disc",
    "harpoon", "hit", "splat", "blast", "salvage", "critical"]
const GAIN_DB := [-18, -19, -16, -16, -18, -14, -18, -17, -17, -21, -16, -14, -22, -15]
const GAP := [0.09, 0.065, 0.16, 0.16, 0.095, 0.21, 0.19, 0.17, 0.16, 0.075, 0.09, 0.22, 0.13, 0.14]
var voices: Array[AudioStreamPlayer] = []
var cooldown: Array[float] = []
var enabled := true
var focus_time := 0.0
var focus_cue := -1
var priority := 0
var variation := 0
var playback := DisplayServer.get_name() != "headless"


func _ready() -> void:
    for i in CLIPS.size():
        var voice := AudioStreamPlayer.new()
        var path := "res://audio/sfx/%s.wav" % CLIPS[i]
        # A fresh command-line checkout can run before the first editor import.
        if FileAccess.file_exists(path):
            voice.stream = AudioStreamWAV.load_from_file(path)
        else:
            voice.stream = load(path) as AudioStream
        voice.volume_db = GAIN_DB[i]
        add_child(voice)
        voices.append(voice)
        cooldown.append(0.0)


func clear() -> void:
    for voice in voices:
        voice.stop()
    _release()
    cooldown.fill(0.0)
    variation = 0


func set_enabled(value: bool) -> void:
    enabled = value
    if not enabled:
        clear()


# Keep a single voice in front of the weapon mix. Never stack gain or voices.
func emphasize(cue: Cue, rank: int) -> void:
    if not enabled or rank < priority or (rank == priority and focus_time > 0.1):
        return
    priority = rank
    focus_cue = cue
    focus_time = 0.17 if rank == 1 else 0.34
    _mix(1.0)
    _start(cue)


func _mix(weight: float) -> void:
    for i in voices.size():
        var gain := 3.0 if i == focus_cue else (-9.0 if priority > 1 else -4.0)
        voices[i].volume_db = GAIN_DB[i] + weight * gain


func _release() -> void:
    focus_time = 0.0
    priority = 0
    focus_cue = -1
    _mix(0.0)


func advance(delta: float) -> void:
    if focus_time > 0:
        focus_time -= delta
        if focus_time <= 0:
            _release()
        elif focus_time < 0.10:
            _mix(focus_time * 10)
    for i in cooldown.size():
        if cooldown[i] > 0.0:
            cooldown[i] -= delta


func play(cue: int) -> void:
    if not enabled or cooldown[cue] > 0.0 or (focus_cue == cue and focus_time > 0.10):
        return
    _start(cue)


func _start(cue: int) -> void:
    cooldown[cue] = GAP[cue]
    variation = (variation + 3) % 7
    var voice := voices[cue]
    voice.pitch_scale = 0.94 + variation * 0.02
    if playback:
        voice.play()
