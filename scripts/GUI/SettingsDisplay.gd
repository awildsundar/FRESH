extends Control
class_name SettingsDisplay

@onready var settings_list: VBoxContainer = $MarginContainer/SettingsList

func _on_reset_settings_pressed() -> void:
	for child in settings_list.get_children():
		if child is SettingsSlider:
			child.slider.value = SettingsManager.get("default_" + child.setting_name)
