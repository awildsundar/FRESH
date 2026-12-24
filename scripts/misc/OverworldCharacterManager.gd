extends CharacterBody3D
class_name OverworldCharacter

#config vars
@export_category("Config")
@export var character: MainCharacterResource
@export var minimap_camera_distance: float = 50.0
@export var mesh_main: Node3D
@export var interact_ray: RayCast3D
@export var scan_shader: MeshInstance3D

@onready var camera_pos: Node3D = $CameraRigComponent
@onready var pcam: PhantomCamera3D = $PhantomCamera3D
@onready var main_menu: MainMenuManager = $"Main Menu"
@onready var minimap_camera: Camera3D = $"Base GUI/Control/MarginContainer/SubViewport/MinimapCamera"
@onready var minimap_shader: MeshInstance3D = $"Base GUI/Control/MarginContainer/SubViewport/MinimapCamera/MinimapShader"
@onready var base_gui: CanvasLayer = $"Base GUI"

var anim_player: AnimationPlayer
var anim_tree: AnimationTree
var look_modifiers: Array[LookAtModifier3D]

var speed: float

var can_move: bool = true
var input_dir: Vector2
var move_dir: Vector3

var last_target: Object = null

var state: BaseState = States.player_states["idle_overworld"]

var overworld_manager: OverWorldManager

func _ready() -> void:
	var character_tree = character.model_scene.instantiate()
	self.add_child(character_tree)
	
	anim_player = character_tree.find_child("AnimationPlayer")
	anim_tree = character_tree.find_child("AnimationTree")
	look_modifiers = character_tree.find_children("*", "LookAtModifier3D") as Array[LookAtModifier3D]
	
	state.enter(self)
	overworld_manager = self.get_tree().current_scene
	scan_shader.hide()
	minimap_shader.show()
	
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
				look_at_interactable(current_target)
				if event.is_action_pressed("interact") && can_move == true:
					current_target.interact()
		

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("main_menu"):
		if main_menu.visible == false && overworld_manager.current_menu == null:
			main_menu.show()
			can_move = false
			if QuestManager.get_quest_progression(QuestManager.active_quest) == 3:
				QuestManager.update_quest()
		else:
			main_menu.hide()
			can_move = true

func _physics_process(delta: float) -> void:
	minimap_camera.global_position = Vector3(global_position.x, minimap_camera_distance, global_position.z)
	minimap_camera.rotation.y = pcam.rotation.y
	
	interact_ray.global_position = camera_pos.global_position
	interact_ray.rotation_degrees = pcam.rotation_degrees
	
	if can_move == true:
		if interact_ray.is_colliding():
			var current_target: Object = interact_ray.get_collider()
			if current_target is BaseInteractable:
				look_at_interactable(current_target)
				if current_target != last_target:
						current_target.toggle_icon_visibility(true)
						last_target = current_target
			else:
				reset_look()
				if last_target != null:
					last_target.toggle_icon_visibility(false)
					last_target = null
		else:
			reset_look()
			if last_target != null:
				last_target.toggle_icon_visibility(false)
				last_target = null
	else:
		if interact_ray.is_colliding():
			var current_target: Object = interact_ray.get_collider()
			if current_target is BaseInteractable:
				current_target.toggle_icon_visibility(false)
	
	
	input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	move_dir = (pcam.global_basis * Vector3(input_dir.x, 0, input_dir.y))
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
	interact_ray.enabled = allowed

func look_at_interactable(object: BaseInteractable) -> void:
	for mod in look_modifiers:
		if object.look_marker == null:
			mod.target_node = object.get_path()
		else:
			mod.target_node = object.look_marker.get_path()

func reset_look() -> void:
	for mod in look_modifiers:
		mod.target_node = NodePath("")
