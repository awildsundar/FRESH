extends Node

signal settings_saved()
signal settings_loaded()
signal save_settings_failed()
signal load_settings_failed()

const SETTINGS_PATH: String = "user://settings.cfg"

#region CONTROLS
var default_mouse_sensitivity: float = 0.3
var mouse_sensitivity: float = 0.3

var default_joypad_sensitivity: float = 3.0
var joypad_sensitivity: float = 3.0
#endregion

#region AUDIO
var default_audio_volume: float = 1.0
var audio_volume: float = 1.0:
	set(value):
		audio_volume = value
		AudioManager.change_bus_volume(0, audio_volume)

var default_music_volume: float = 1.0
var music_volume: float = 1.0:
	set(value):
		music_volume = value
		AudioManager.change_bus_volume(2, music_volume)

var default_sfx_volume: float = 1.0
var sfx_volume: float = 1.0:
	set(value):
		sfx_volume = value
		AudioManager.change_bus_volume(3, sfx_volume)

var default_ui_volume: float = 1.0
var ui_volume: float = 1.0:
	set(value):
		ui_volume = value
		AudioManager.change_bus_volume(4, ui_volume)
#endregion

func _ready() -> void:
	load_setttings()

func save_settings() -> void:
	var config := ConfigFile.new()
	var saveable_settings: Array = get_property_list()
	
	for setting: Dictionary in saveable_settings:
		if "default_" not in setting["name"]:
			config.set_value("settings", setting["name"], self.get(setting["name"]))
	
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_error("SettingsManager: Failed to save settings: " + error_string(error))
		save_settings_failed.emit()
	else:
		settings_saved.emit()

func load_setttings() -> void:
	var config := ConfigFile.new()
	
	var error := config.load(SETTINGS_PATH)
	if error != OK:
		push_error("SettingsManager: Failed to load settings: " + error_string(error))
		load_settings_failed.emit()
	else:
		var loadable_settings: PackedStringArray = config.get_section_keys("settings")
		for setting: String in loadable_settings:
			self.set(setting, config.get_value("settings", setting))
		
		settings_loaded.emit()
