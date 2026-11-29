extends Node

const SETTINGS_PATH: String = "user://settings.cfg"

# CONTROLS
var default_mouse_sensitivity: float = 0.3
var mouse_sensitivity: float = 0.3

var default_joypad_sensitivity: float = 3.0
var joypad_sensitivity: float = 3.0

# AUDIO
var default_audio_volume: float = 1.0
var audio_volume: float = 1.0:
	set(value):
		audio_volume = value
		AudioManager.change_bus_volume(0, audio_volume)

var default_music_volume: float = 1.0
var music_volume: float = 1.0:
	set(value):
		audio_volume = value
		AudioManager.change_bus_volume(2, audio_volume)

var default_sfx_volume: float = 1.0
var sfx_volume: float = 1.0:
	set(value):
		audio_volume = value
		AudioManager.change_bus_volume(3, audio_volume)

var default_ui_volume: float = 1.0
var ui_volume: float = 1.0:
	set(value):
		audio_volume = value
		AudioManager.change_bus_volume(4, audio_volume)

func save_settings() -> void:
	var config := ConfigFile.new()
	
	config.set_value("gameplay", "mouse_sensitivity", mouse_sensitivity)
	config.set_value("gameplay", "joypad_sensitivity", joypad_sensitivity)
	
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_error("SettingsManager: Failed to save settings: " + error_string(error))

func load_setttings() -> void:
	var config := ConfigFile.new()
	
	var error := config.load(SETTINGS_PATH)
	if error != OK:
		push_error("SettingsManager: Failed to load settings: " + error_string(error))
	
	mouse_sensitivity = config.get_value("gameplay", "mouse_sensitivity")
	joypad_sensitivity = config.get_value("gameplay", "joypad_sensitivity")
