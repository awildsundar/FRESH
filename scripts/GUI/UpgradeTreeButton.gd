extends TextureButton
class_name SkillButton

enum UPGRADE_TYPE {
	SPECIAL,
	SYNERGY
}

@export var upgrade_type: UPGRADE_TYPE = UPGRADE_TYPE.SPECIAL
@export var character: MainCharacterResource
@export var recipe: Dictionary[Item, int]
@export var special_attack: SpecialAttack
@export var synergy_attack: SynergyAttack

@export var share_parent: bool
@export var shared_parent: SkillButton
@export var shared_child: SkillButton

@onready var parent: Node = self.get_parent()
@onready var branch: Line2D = $Branch
@onready var branch2: Line2D = $Branch2

var skill

func _ready() -> void:
	match upgrade_type:
		UPGRADE_TYPE.SPECIAL:
			skill = special_attack
		UPGRADE_TYPE.SYNERGY:
			skill = synergy_attack
	
	if parent is SkillButton:
		branch.add_point(self.global_position + self.size / 2)
		branch.add_point(parent.global_position + parent.size / 2)
		disabled = !is_parent_unlocked()
	if shared_parent != null:
		branch2.add_point(self.global_position + self.size / 2)
		branch2.add_point(shared_parent.global_position + shared_parent.size / 2)
		disabled = !is_parent_unlocked(shared_parent)
	
	_show_lock_status()

func is_parent_unlocked(p: Node = parent) -> bool:
	if p is SkillButton:
		if p.special_attack != null:
			if p.special_attack.unlocked == false:
				return false
			else:
				return true
		elif p.synergy_attack != null:
			if p.synergy_attack.unlocked == false:
				return false
			else:
				return true
	return false

func _on_pressed() -> void:
	if skill.unlocked == false:
		if _check_recipe() == true:
			skill.unlocked = true
			_show_lock_status()
			
			for drop: Item in recipe.keys():
				if DataManager.inventory.get(drop) == 1:
					DataManager.inventory.erase(drop)
				else:
					DataManager.inventory[drop] -= 1
				DataManager.inventory_updated.emit()
			
			if skill is SpecialAttack:
				character.special_attack = skill
			else:
				DataManager.synergy_attack = skill
		else:
			return
	else:
		if skill is SpecialAttack:
			character.special_attack = skill
		else:
			DataManager.synergy_attack = skill
	
	var skills: Array = self.get_children()
	if shared_child != null:
		skills.append(shared_child)
	
	for s: Node in skills:
		if s is SkillButton:
			s.disabled = false

func _check_recipe() -> bool:
	if DataManager.inventory.has_all(recipe.keys()):
		for drop: Item in recipe.keys():
			if DataManager.inventory.get(drop) < recipe.get(drop):
				return false
		return true
	else:
		return false

func _show_lock_status() -> void:
	if skill.unlocked == true:
		self.self_modulate = Color.WHITE
		if is_parent_unlocked():
			branch.default_color = Color.GREEN
		if shared_parent != null:
			if is_parent_unlocked(shared_parent):
				branch2.default_color = Color.GREEN
		
		for button in self.get_children():
			if button is SkillButton:
				button.disabled = false
