extends Resource
class_name Item

enum ITEM_TYPE {
	STORY,
	DROP,
	FOOD,
	CLOTHING
}

@export_category("Basics")
@export var item_type: ITEM_TYPE
@export var item_name: String
@export var icon: Texture2D
@export_multiline var description: String
@export var price: int

@export_category("Stats")
@export var hp: int
@export var atk: int
@export var def: int
@export var speed: int

@export_category("Food Settings")
@export var digestion_time: int = 1

@export_category("Clothes Settings")
@export var brand: String
@export var clothing_set: String
@export var status_effect: StatusEffect
