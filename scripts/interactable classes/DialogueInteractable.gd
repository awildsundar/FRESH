extends BaseInteractable
class_name DialogueInteractable

@export var dialogue: DialogueResource
@export var cue: String = "start"
@export var npc_enabled: bool = false
@export var npc_name: String
@export var quest: Quest
@export var anim_player: AnimationPlayer
@export var animation_name: String

@onready var anim_tree: AnimationTree = self.get_animation_tree()

var cutscene_enabled: bool = false

func _ready() -> void:
	if anim_player != null:
		cutscene_enabled = true
	
	if minimap_icon != null:
		minimap_icon.icon.texture = minimap_icon.ICON_TEXTURES[minimap_icon.ICON_TYPE.DIALOGUE]
	
	if npc_enabled == true:
		var npc_component: NPCComponent = NPCComponent.new()
		self.add_child(npc_component)

func disable_cutscene() -> void:
	anim_player = null
	cutscene_enabled = false

func disable_interaction() -> void:
	self.set_script(null)

func change_dialogue(new_dialogue: DialogueResource, new_cue: String = "start", cutscene: bool = false) -> void:
	dialogue = new_dialogue
	cue = new_cue
	cutscene_enabled = cutscene
	DialogueManager.show_dialogue_balloon(dialogue, cue, cutscene_enabled, [self])

func anim_play(s_mark: String = "", e_mark: String = "") -> void:
	anim_player.play_section_with_markers(animation_name, s_mark, e_mark)

func interact() -> void:
	if dialogue == null:
		printerr("Missing dialogue!")
	if cutscene_enabled == true:
		if anim_player == null:
			printerr("Missing animation player!")
		elif animation_name == null:
			printerr("Missing animation name!")
	
	DialogueManager.show_dialogue_balloon(dialogue, cue, cutscene_enabled, [self])
