extends Control
class_name SettingsDisplay

@onready var settings_list: VBoxContainer = $MarginContainer/SettingsList

func _ready() -> void:
	SettingsManager.load_settings_failed.connect(_on_reset_settings_pressed)

func _on_reset_settings_pressed() -> void:
	for child in settings_list.get_children():
		if child is SettingsSlider:
			child.slider.value = SettingsManager.get("default_" + child.setting_name)

func _on_save_settings_pressed() -> void:
	SettingsManager.save_settings()

func _on_load_settings_pressed() -> void:
	SettingsManager.load_setttings()
