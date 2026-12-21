extends Node3D
class_name OverworldCameraRigManager

@export var min_angle: float = -89.9
@export var max_angle: float = 50

@export var lock_on_distance: float = 10.0

@onready var dialogue_camera_pos: Marker3D = $"../DialogueCameraPos"
@onready var pcam: PhantomCamera3D = $"../PhantomCamera3D"
@onready var spring_length: float = pcam.get_spring_length()

var player: OverworldCharacter

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player = get_parent()
	
	DialogueManager.dialogue_started.connect(_dialogue_started_or_stopped.bind(true))
	DialogueManager.dialogue_ended.connect(_dialogue_started_or_stopped.bind(false))

func _process(delta: float) -> void:
	var pcam_rotation_degrees: Vector3

	var h_look: float = Input.get_axis("look_left", "look_right")
	var v_look: float = Input.get_axis("look_up", "look_down")
	pcam_rotation_degrees = pcam.get_third_person_rotation_degrees()
	pcam_rotation_degrees.y -= h_look * SettingsManager.joypad_sensitivity
	pcam_rotation_degrees.x -= v_look * SettingsManager.joypad_sensitivity
	pcam_rotation_degrees.x = clampf(pcam_rotation_degrees.x, min_angle, max_angle)
	pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)

func _physics_process(delta: float) -> void:
	self.global_position = lerp(global_position, self.global_position, 0.25)

func _dialogue_started_or_stopped(_resource: DialogueResource, value: bool) -> void:
	if value == true:
		zoom_cam(true, true)
	else:
		zoom_cam(false, true)

func zoom_cam(value: bool, dialogue: bool = false) -> void:
	if value == true:
		if dialogue:
			pcam.follow_target = dialogue_camera_pos
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(pcam, "spring_length", 1.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		pcam.follow_target = self
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(pcam, "spring_length", spring_length, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		get_tree().quit()
	
	if event.is_action_pressed("unlock_mouse"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
	if event is InputEventMouseMotion:
		if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
			if player.overworld_manager.current_menu is DialogueDisplay:
				if player.overworld_manager.current_menu.responses_menu.visible == false:
					_free_cam(event)
			else:
				_free_cam(event)

func _free_cam(event: InputEvent) -> void:
	if pcam.look_at_mode != pcam.LookAtMode.NONE:
		pcam.look_at_mode = pcam.LookAtMode.NONE
	
	var pcam_rotation_degrees: Vector3
	
	pcam_rotation_degrees = pcam.get_third_person_rotation_degrees()
	pcam_rotation_degrees.x -= event.relative.y * SettingsManager.mouse_sensitivity
	pcam_rotation_degrees.x = clampf(pcam_rotation_degrees.x, min_angle, max_angle)
	pcam_rotation_degrees.y -= event.relative.x * SettingsManager.mouse_sensitivity
	pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)
