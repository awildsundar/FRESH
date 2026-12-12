extends HBoxContainer
class_name SettingsSlider

@onready var display: Label = $Display
@onready var slider: HSlider = $Slider

@export var setting_name: StringName
@export var min_value: float = 0.0
@export var max_value: float = 1.0
@export var step: float = 0.1

func _ready() -> void:
	slider.step = step
	
	slider.value = SettingsManager.get(setting_name)
	display.text = setting_name.capitalize() + ": " + str(remap(SettingsManager.get(setting_name), min_value, max_value, 0.0, 1.0))
	
	slider.min_value = min_value
	slider.max_value = max_value
	
	SettingsManager.settings_loaded.connect(_on_settings_loaded)
	SettingsManager.load_settings_failed.connect(_on_settings_load_failed)
	

func _on_slider_value_changed(value: float) -> void:
	SettingsManager.set(setting_name, value)
	display.text = setting_name.capitalize() + ": " + str(remap(SettingsManager.get(setting_name), min_value, max_value, 0.0, 1.0))

func _on_settings_loaded() -> void:
	slider.value = SettingsManager.get(setting_name)
	display.text = setting_name.capitalize() + ": " + str(remap(SettingsManager.get(setting_name), min_value, max_value, 0.0, 1.0))

func _on_settings_load_failed() -> void:
	SettingsManager.set(setting_name, SettingsManager.get("default_" + setting_name))
	SettingsManager.save_settings()
