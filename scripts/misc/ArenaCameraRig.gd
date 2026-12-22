extends Node3D
class_name ArenaCameraRigManager

@export var min_angle: float = -89.9
@export var max_angle: float = 50

@export var lock_on_distance: float = 10.0

@onready var pcam: PhantomCamera3D = $"../PhantomCamera3D"
@onready var spring_length: float = pcam.get_spring_length()

var player: ArenaCharacter

var locked_on: bool = false
var current_target: Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player = get_parent()

func _process(delta: float) -> void:
	if locked_on == false:
		_joypad_free_cam()
	else:
		_locked_cam(delta)

func zoom_cam(value: bool) -> void:
	if value == true:
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(pcam, "spring_length", 2.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(pcam, "spring_length", spring_length, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		get_tree().quit()
	elif event.is_action_pressed("lock_on"):
		toggle_lock()

	if event is InputEventMouseMotion:
		if locked_on == false:
			_mouse_free_cam(event)

func toggle_lock() -> void:
	if locked_on:
		current_target = null
		locked_on = false
	else:
		current_target = find_nearest_candidate()
		locked_on = true

func find_nearest_candidate() -> Enemy:
	var candidates: Array = player.arena_manager.enemies
	var nearest: Node3D = null
	
	for unwanted_candidate: Enemy in candidates:
		if unwanted_candidate.state == States.enemy_states["death"]:
			candidates.erase(unwanted_candidate)
	
	var max_distance: float = lock_on_distance
	for candidate: Enemy in candidates:
		if is_instance_valid(candidate) and candidate.is_queued_for_deletion() == false:
			var dist: float = player.global_position.distance_to(candidate.global_position)
			if dist < max_distance and player.camera.is_position_in_frustum(candidate.global_position):
				max_distance = dist
				nearest = candidate
	
	return nearest

func _locked_cam(delta: float) -> void:
	pass

#region Free Camera Movement

func _mouse_free_cam(event: InputEvent) -> void:
	var pcam_rotation_degrees: Vector3
	
	pcam_rotation_degrees = pcam.get_third_person_rotation_degrees()
	pcam_rotation_degrees.x -= event.relative.y * SettingsManager.mouse_sensitivity
	pcam_rotation_degrees.x = clampf(pcam_rotation_degrees.x, min_angle, max_angle)
	pcam_rotation_degrees.y -= event.relative.x * SettingsManager.mouse_sensitivity
	pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)

func _joypad_free_cam() -> void:
	var pcam_rotation_degrees: Vector3
	
	var h_look: float = Input.get_axis("look_left", "look_right")
	var v_look: float = Input.get_axis("look_up", "look_down")
	pcam_rotation_degrees = pcam.get_third_person_rotation_degrees()
	pcam_rotation_degrees.y -= h_look * SettingsManager.joypad_sensitivity
	pcam_rotation_degrees.x -= v_look * SettingsManager.joypad_sensitivity
	pcam_rotation_degrees.x = clampf(pcam_rotation_degrees.x, min_angle, max_angle)
	pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)

#endregion
