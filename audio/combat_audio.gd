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
    cooldown.fill(0.0)
    variation = 0


func set_enabled(value: bool) -> void:
    enabled = value
    if not enabled:
        clear()


func advance(delta: float) -> void:
    for i in cooldown.size():
        if cooldown[i] > 0.0:
            cooldown[i] -= delta


func play(cue: int) -> void:
    if not enabled or cooldown[cue] > 0.0:
        return
    cooldown[cue] = GAP[cue]
    variation = (variation + 3) % 7
    var voice := voices[cue]
    voice.pitch_scale = 0.94 + variation * 0.02
    if playback:
        voice.play()
