extends Node3D
class_name NPCComponent

@export var npc_name: String
@export var anim_tree: AnimationTree

var overworld_manager: OverWorldManager

var look_modifiers: Array[LookAtModifier3D]
var look_marker: Marker3D = Marker3D.new()

func _ready() -> void:
	overworld_manager = self.get_tree().current_scene
	
	if npc_name == "":
		var parent: Variant = self.get_parent()
		if parent is OverworldCharacter:
			npc_name = parent.character.character_name
			look_modifiers = parent.look_modifiers
		elif parent is DialogueInteractable:
			npc_name = parent.npc_name
			anim_tree = parent.anim_tree
		else:
			printerr("NPCComponent: Unable to set name! " + str(self.get_path()))
	
	var dialogue_state_context: DialogueStateContext = DialogueStateContext.new()
	dialogue_state_context.alias = npc_name
	dialogue_state_context.target = self
	add_child(dialogue_state_context)
	
	add_child(look_marker)
	
	DialogueManager.dialogue_started.connect(_start_setup)
	DialogueManager.dialogue_ended.connect(_end_setup)

func _start_setup(_resource: DialogueResource) -> void:
	if self.get_parent() is OverworldCharacter:
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(anim_tree, "parameters/locomotion to dialogue/blend_amount", 1.0, 0.25)
	
	overworld_manager.current_menu.dialogue_label.spoke.connect(_talk.bind(overworld_manager.current_menu.dialogue_label))
	overworld_manager.current_menu.dialogue_label.is_typing_changed.connect(_is_typing_changed)
	overworld_manager.current_menu.dialogue_container.child_order_changed.connect(_connect_concurrent_dialogue_signals)

func _connect_concurrent_dialogue_signals() -> void:
	if overworld_manager.current_menu is DialogueDisplay:
		for container: MarginContainer in overworld_manager.current_menu.dialogue_container.get_children():
			if container is ConcurrentDialogueContainer:
				container.dialogue_label.spoke.connect(_talk.bind(container.dialogue_label))
				container.dialogue_label.is_typing_changed.connect(_is_typing_changed)

func _end_setup(_resource: DialogueResource) -> void:
	if self.get_parent() is OverworldCharacter:
		anim_tree.set("parameters/emote/transition_request", "idle")
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(anim_tree, "parameters/locomotion to dialogue/blend_amount", 0.0, 0.25)
	
	overworld_manager.current_menu.dialogue_label.spoke.disconnect(_talk)
	overworld_manager.current_menu.dialogue_label.is_typing_changed.disconnect(_is_typing_changed)
	overworld_manager.current_menu.dialogue_container.child_order_changed.disconnect(_connect_concurrent_dialogue_signals)

func emote(emotion: String) -> void:
	anim_tree.set("parameters/emote/transition_request", emotion)

func look_at_object(object: Node3D) -> void:
	if look_modifiers != []:
		for mod in look_modifiers:
			mod.target_node = object.get_path()

func look_at_position(look_position: Vector3) -> void:
	if look_modifiers != []:
		look_marker.global_position = look_position
		for mod in look_modifiers:
			mod.target_node = look_marker.get_path()

func reset_look() -> void:
	if look_modifiers != []:
		for mod in look_modifiers:
			mod.target_node = NodePath("")

func _talk(letter: String, letter_index: int, speed: float, dialogue_label: DialogueLabel) -> void:
	var line: DialogueLine = dialogue_label.dialogue_line
	var talk_blend: float = 0.0
	
	if line.character == npc_name:
		if line.has_tag("thought"):
			talk_blend = 0.0
		elif letter in dialogue_label.pause_at_characters + " ():~[]/":
			talk_blend = 0.0
		else:
			anim_tree.set("parameters/talking_speed/scale", speed)
			if line.has_tag("mouth_size"):
				talk_blend = float(line.get_tag_value("mouth_size"))
			else:
				talk_blend = 1.0
	else:
		talk_blend = 0.0

	var tween: Tween = get_tree().create_tween()
	tween.tween_property(anim_tree, "parameters/talking/add_amount", talk_blend, 0.1)

func _is_typing_changed(value: bool) -> void:
	if value == false:
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(anim_tree, "parameters/talking/add_amount", 0.0, 0.1)
