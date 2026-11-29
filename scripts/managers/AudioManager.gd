extends Node

@export_group("UI Audio")
@export var ui_focus_audio: AudioStream
@export var ui_select_audio: AudioStream
@export var ui_cancel_audio: AudioStream
@export var ui_success_audio: AudioStream
@export var ui_error_audio: AudioStream

@onready var music: AudioStreamPlayer = $Music
@onready var ui_sfx: AudioStreamPlayer = $UI_SFX

func change_bus_volume(bus: int, volume: float) -> void:
	AudioServer.set_bus_volume_db(bus, linear_to_db(volume))

func toggle_muffle(value: bool) -> void:
	var effect: AudioEffectLowPassFilter = AudioServer.get_bus_effect(1, 0)
	
	if value == true:
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(effect, "cutoff_hz", 750, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(effect, "cutoff_hz", 20500, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func play_music(stream: AudioStream, from_position: float = 0.0) -> void:
	music.stream = stream
	music.play(from_position)

func play_ui_sfx(stream: AudioStream, from_position: float = 0.0) -> void:
	ui_sfx.stream = stream
	ui_sfx.play(from_position)
