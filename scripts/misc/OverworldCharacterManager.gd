extends CharacterBody3D
class_name OverworldCharacter

#config vars
@export_category("Config")
@export var character: CharacterResource
@export var minimap_camera_distance: float = 50.0
@export var mesh_main: Node3D
@export var interact_ray: RayCast3D
@export var anim_player: AnimationPlayer
@export var anim_tree: AnimationTree
@export var scan_shader: MeshInstance3D

@onready var camera: Camera3D = $SpringArm3D/Camera3D
@onready var camera_rig: SpringArm3D = $SpringArm3D
@onready var main_menu: MainMenuManager = $"Main Menu"
@onready var minimap_camera: Camera3D = $"Base GUI/Control/MarginContainer/SubViewport/MinimapCamera"
@onready var base_gui: CanvasLayer = $"Base GUI"

var speed: float

var can_move: bool = true
var input_dir: Vector2
var move_dir: Vector3

var last_target: Object = null

var state: BaseState = States.player_states["idle_overworld"]

var overworld_manager: OverWorldManager

func _ready() -> void:
	state.enter(self)
	overworld_manager = self.get_tree().current_scene
	scan_shader.hide()
	
	speed = character.base_speed
	
	DialogueManager.dialogue_started.connect(enable_movement.bind(false))
	DialogueManager.dialogue_ended.connect(enable_movement.bind(true))

func _unhandled_input(event: InputEvent) -> void:
	if can_move == true:
		if event.is_action_pressed("toggle_enemy_visibility") && DataManager.arena_enemy_count.is_empty():
			overworld_manager.show_enemy_locations()
		
		if interact_ray.is_colliding():
			var current_target: Object = interact_ray.get_collider()
			if current_target is BaseInteractable:
				if event.is_action_pressed("interact") && can_move == true:
					current_target.interact()
	
	interact_ray.rotation_degrees.x = -camera_rig.rotation_degrees.x
	interact_ray.global_rotation_degrees.y = camera_rig.global_rotation_degrees.y - 180.0

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("main_menu"):
		if main_menu.visible == false && overworld_manager.current_menu == null:
			main_menu.show()
			can_move = false
			if QuestManager.get_active_quest_current_step() == 3:
				QuestManager.update_quest()
		else:
			main_menu.hide()
			can_move = true

func _physics_process(delta: float) -> void:
	minimap_camera.global_position = Vector3(global_position.x, minimap_camera_distance, global_position.z)
	minimap_camera.rotation.y = camera_rig.rotation.y
	
	if interact_ray.is_colliding():
		var current_target: Object = interact_ray.get_collider()
		if current_target is BaseInteractable:
			if current_target != last_target:
				current_target.toggle_icon_visibility(true)
				last_target = current_target
		else:
			if last_target != null:
				last_target.toggle_icon_visibility(false)
				last_target = null
	else:
			if last_target != null:
				last_target.toggle_icon_visibility(false)
				last_target = null
	
	
	input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	move_dir = (camera.global_basis * Vector3(input_dir.x, 0, input_dir.y))
	move_dir = Vector3(move_dir.x, 0, move_dir.z).normalized()
	
	state.transition(self)
	state.update(self, delta)

##Changes the current state and runs the proper functions
func change_state_to(next_state: BaseState) -> void:
	state.exit(self)
	state = next_state
	state.enter(self)

##Rotates player mesh based on direction of input
func turn_to(dir: Vector3) -> void:
	if dir:
		var yaw := atan2(dir.x, dir.z)
		yaw = lerp_angle(rotation.y, yaw, 0.25)
		rotation.y = yaw

func enable_movement(_resource: DialogueResource, allowed: bool) -> void:
	can_move = allowed
	
	if allowed == false && overworld_manager.current_menu is DialogueDisplay:
		overworld_manager.current_menu.dialogue_label.spoke.connect(talk)

func talk(letter: String, letter_index: int, speed: float) -> void:
	var dialogue_label: DialogueLabel = overworld_manager.current_menu.dialogue_label
	var talk_blend: float = 0.0
	
	if dialogue_label.dialogue_line.character == character.character_name:
		if letter in dialogue_label.pause_at_characters:
			talk_blend = 0.0
		else:
			anim_tree.set("parameters/talking_speed/scale", speed + 1.0)
			if dialogue_label.dialogue_line.has_tag("mouth_size"):
				talk_blend = float(dialogue_label.dialogue_line.get_tag_value("mouth_size"))
			else:
				talk_blend = 1.0
	else:
		talk_blend = 0.0
	
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(anim_tree, "parameters/talk/add_amount", talk_blend, 0.25)
