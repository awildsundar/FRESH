extends Menu
class_name UpgradeManager

@export var first_button: SkillButton
@onready var inventory: VBoxContainer = $Control/HBoxContainer/Panel/MarginContainer/ScrollContainer/Inventory

var player: OverworldCharacter

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	player.can_move = false
	player.overworld_manager.current_menu = self
	DataManager.inventory_updated.connect(_populate_inventory)
	_populate_inventory()
	first_button.grab_focus()

func _on_exit_pressed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.can_move = true
	player.overworld_manager.current_menu = null
	first_button.release_focus()
	self.queue_free()

func _populate_inventory() -> void:
	for child in inventory.get_children():
		child.queue_free()
	
	for item in DataManager.inventory:
		var item_display: Button = Button.new()
		item_display.icon = item.icon
		if DataManager.inventory[item] > 1:
			item_display.text = "%s x%d" % [item.item_name, DataManager.inventory[item]]
		else:
			item_display.text = item.item_name
		
		item_display.alignment = HORIZONTAL_ALIGNMENT_LEFT
		item_display.add_theme_font_size_override("font_size", 40)
		inventory.add_child(item_display)
