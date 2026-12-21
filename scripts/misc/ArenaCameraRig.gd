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
var initial_global_position: Vector3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player = get_parent()
	initial_global_position = self.global_position

func _process(delta: float) -> void:
	var pcam_rotation_degrees: Vector3
	
	if locked_on == false:
		var h_look: float = Input.get_axis("look_left", "look_right")
		pcam_rotation_degrees = pcam.get_third_person_rotation_degrees()
		pcam_rotation_degrees.y -= h_look * SettingsManager.joypad_sensitivity
		pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)
	var v_look: float = Input.get_axis("look_up", "look_down")
	pcam_rotation_degrees = pcam.get_third_person_rotation_degrees()
	pcam_rotation_degrees.x -= v_look * SettingsManager.joypad_sensitivity
	pcam_rotation_degrees.x = clampf(pcam_rotation_degrees.x, min_angle, max_angle)
	pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)

func _physics_process(delta: float) -> void:
	self.global_position = lerp(global_position, self.global_position, 0.25)
	
	if locked_on == true && is_instance_valid(current_target):
		_locked_cam()
	else:
		locked_on = false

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
	
	if event.is_action_pressed("lock_on"):
		locked_on = !locked_on
		var enemy: Node3D = find_nearest_candidate()
		if locked_on and enemy != null:
			_set_target(enemy)
		else:
			locked_on = false

	if locked_on:
		if Input.is_action_just_pressed("switch_view_left"):
			switch_target("left")
		elif Input.is_action_just_pressed("switch_view_right"):
			switch_target("right")
	else:
		for enemy: Enemy in player.arena_manager.enemies:
			enemy.lock_on_indicator.hide()
		
	if event is InputEventMouseMotion:
		if locked_on == false:
			_free_cam(event)

func find_nearest_candidate() -> Node3D:
	var candidates: Array = player.arena_manager.enemies
	var nearest: Node3D = null
	
	for unwanted_candidate in candidates:
		if unwanted_candidate.state == States.enemy_states["death"]:
			candidates.erase(unwanted_candidate)
	
	for candidate in candidates:
		if is_instance_valid(candidate) and candidate.is_queued_for_deletion() == false:
			var dist: float = player.global_position.distance_to(candidate.global_position)
			if dist < lock_on_distance and pcam.is_position_in_frustum(candidate.global_position):
				nearest = candidate
	
	return nearest


func switch_target(dir: String) -> void:
	if not current_target or not pcam: return
	
	var candidates: Array = player.arena_manager.enemies
	var best_candidate: Node3D = null
	var closest_screen_dist: float = INF
	
	var current_screen_pos: Vector2 = pcam.unproject_position(current_target.global_position)
	
	for candidate in candidates:
		if candidate == current_target: continue
		if not is_instance_valid(candidate): continue
		if candidate.hp <= 0.0: continue
		
		if player.global_position.distance_to(candidate.global_position) > lock_on_distance: continue
		
		if not pcam.is_position_in_frustum(candidate.global_position): continue
		
		var candidate_screen_pos: Vector2 = pcam.unproject_position(candidate.global_position)
		
		var diff_x: float = candidate_screen_pos.x - current_screen_pos.x
		var diff_y: float = abs(candidate_screen_pos.y - current_screen_pos.y)
		
		var is_correct_dir: bool = false
		if dir == "right" and diff_x < 0.0: is_correct_dir = true
		if dir == "left" and diff_x > 0.0: is_correct_dir = true
		
		if is_correct_dir:
			var score: float = abs(diff_x) + (diff_y * 2.0)
			
			if score < closest_screen_dist:
				closest_screen_dist = score
				best_candidate = candidate
		
		if is_instance_valid(best_candidate):
			_set_target(best_candidate)

func _set_target(target: Node3D) -> void:
	current_target = target
	target.lock_on_indicator.show()
	
	if player is ArenaCharacter:
		for enemy: Enemy in player.arena_manager.enemies:
			if enemy != target:
				enemy.lock_on_indicator.hide()

func _free_cam(event: InputEvent) -> void:
	if pcam.look_at_mode != pcam.LookAtMode.NONE:
		pcam.look_at_mode = pcam.LookAtMode.NONE
	
	var pcam_rotation_degrees: Vector3
	
	pcam_rotation_degrees = pcam.get_third_person_rotation_degrees()
	pcam_rotation_degrees.x -= event.relative.y * SettingsManager.mouse_sensitivity
	pcam_rotation_degrees.x = clampf(pcam_rotation_degrees.x, min_angle, max_angle)
	pcam_rotation_degrees.y -= event.relative.x * SettingsManager.mouse_sensitivity
	pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)

func _locked_cam() -> void:
	pcam.look_at_mode = pcam.LookAtMode.SIMPLE
	pcam.look_at_target = current_target
