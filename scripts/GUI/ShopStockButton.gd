extends Button
class_name ShopStockButton

var item: Item
var shop_manager: ShopManager
var is_stock: bool = true

func _ready() -> void:
	text = "$" + str(item.price)
	icon = item.icon
	DataManager.cash_updated.connect(disable_stock)
	self.focus_entered.connect(item_hovered)
	self.mouse_entered.connect(item_hovered)

func item_hovered() -> void:
	shop_manager.item_icon.texture = item.icon
	shop_manager.item_name.text = item.item_name
	shop_manager.item_description.text = item.description
	shop_manager.item_stats.text = "ATK: %d
	DEF: %d
	SPEED: %d
	OWNED: x%d" % [item.atk, item.def, item.speed, find_item_instances(item)]

func find_item_instances(searchable_item: Item) -> int:
	return DataManager.inventory.get(searchable_item, 0)

func disable_stock(cash: int) -> void:
	if is_stock == true:
		if cash < item.price:
			self.disabled = true

func _on_pressed() -> void:
	if is_stock == true:
		if DataManager.cash < item.price:
			return
		else:
			DataManager.cash -= item.price
			shop_manager.shop.level_progression += 1
		
		if DataManager.inventory.get(item) != null:
			DataManager.inventory[item] += 1
		else:
			DataManager.inventory[item] = 1
		DataManager.inventory_updated.emit()
		
		if item.item_type == item.ITEM_TYPE.CLOTHING:
			disabled = true
		
		shop_manager.item_stats.text = "ATK: %d
		DEF: %d
		SPEED: %d
		OWNED: x%d" % [item.atk, item.def, item.speed, find_item_instances(item)]
	else:
		DataManager.cash += item.price
		if DataManager.inventory.get(item) == 1:
			DataManager.inventory.erase(item)
			self.queue_free()
		else:
			DataManager.inventory[item] -= 1
			shop_manager.item_stats.text = "ATK: %d
			DEF: %d
			SPEED: %d
			OWNED: x%d" % [item.atk, item.def, item.speed, find_item_instances(item)]
		DataManager.inventory_updated.emit()
		
