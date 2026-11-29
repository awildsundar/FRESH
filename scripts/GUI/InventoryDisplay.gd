extends Control
class_name InventoryDisplay

@onready var shards_cash_display: Label = $Panel/MarginContainer/VBoxContainer/ShardsCashDisplay
@onready var inventory_display: VBoxContainer = $Panel/MarginContainer/VBoxContainer/ScrollContainer/InventoryDisplay
@onready var character_display: HBoxContainer = $Panel/MarginContainer/VBoxContainer/CharacterDisplay

var active_character: CharacterResource

func _ready() -> void:
	active_character = DataManager.unlocked_characters.front()
	DataManager.connect("inventory_updated", inventory_updated)
	DataManager.connect("shards_updated", shards_cash_updated)
	DataManager.connect("cash_updated", shards_cash_updated)
	
	populate_character_list()
	
	shards_cash_display.text = "SHARDS: %d CASH: %d" % [DataManager.shards, DataManager.cash]

func populate_character_list() -> void:
	for child in character_display.get_children():
		child.queue_free()
	
	for character in DataManager.unlocked_characters:
		var button: Button = Button.new()
		button.text = character.character_name
		button.add_theme_font_size_override("font_size", 60)
		button.pressed.connect(active_character_changed.bind(character))
		
		character_display.add_child(button)

func active_character_changed(character: CharacterResource) -> void:
	active_character = character
	print(active_character)

func inventory_updated() -> void:
	for child in inventory_display.get_children():
		child.queue_free()
	
	for item: Item in DataManager.inventory.keys():
		var item_display: Button = Button.new()
		item_display.icon = item.icon
		if DataManager.inventory[item] > 1:
			item_display.text = "%s x%d" % [item.item_name, DataManager.inventory[item]]
		else:
			item_display.text = item.item_name
		
		item_display.alignment = HORIZONTAL_ALIGNMENT_LEFT
		item_display.add_theme_font_size_override("font_size", 40)
		item_display.pressed.connect(item_pressed.bind(item))
		
		inventory_display.add_child(item_display)
	
	if DataManager.inventory.is_empty() == false:
		inventory_display.get_children()[0].grab_focus()

func item_pressed(item: Item) -> void:
	if item.item_type == item.ITEM_TYPE.FOOD:
		active_character.base_atk += item.atk
		active_character.base_def += item.def
		active_character.base_speed += item.speed
		
		print(active_character.base_atk)
		print(active_character.base_def)
		print(active_character.base_speed)
		
		if DataManager.inventory.get(item, 0) > 1:
			DataManager.inventory[item] -= 1
		else:
			DataManager.inventory.erase(item)
	
	DataManager.inventory_updated.emit()

func shards_cash_updated(_value: int) -> void:
	shards_cash_display.text = "SHARDS: %d CASH: %d" % [DataManager.shards, DataManager.cash]
