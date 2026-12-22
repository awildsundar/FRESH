extends BasePlayerState
class_name SwitchPlayerState

var closest_character: ArenaCharacter = null
var previous_closest: ArenaCharacter = null

var scan_material: ShaderMaterial
var highlight_material: ShaderMaterial = preload("uid://pfllfc246ru4")

##Runs when state is entered
func enter(player: ArenaCharacter) -> void:
	player.camera_rig.zoom_cam(true)
	Engine.time_scale = 0.25
	
	for character in player.arena_manager.characters:
		if character == player:
			continue
		for mesh: MeshInstance3D in character.meshes:
			mesh.material_overlay = highlight_material.duplicate(true)
	
	scan_material = player.camera.get_child(0).mesh.material
	var tween: Tween = player.get_tree().create_tween()
	tween.tween_property(scan_material, "shader_parameter/tint_strength", 1.0, 0.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

##Runs a frame before update is called, allows for transitions
func transition(player: ArenaCharacter) -> void:
	if Input.is_action_just_released("switch_control"):
		if closest_character != null:
			player.arena_manager.change_control_to(closest_character)
		else:
			player.change_state_to(States.player_states["idle_arena"])
	
	await player.get_tree().create_timer(0.5).timeout
	player.change_state_to(States.player_states["idle_arena"])

##Runs during a state
func update(player: ArenaCharacter, delta: float) -> void:
	var closest_dist: float = INF
	var screen_center: Vector2 = player.get_viewport().get_visible_rect().size / 2.0
	
	if previous_closest != null:
		for mesh: MeshInstance3D in previous_closest.meshes:
			mesh.material_overlay.set("shader_parameter/base_color", Color.WHITE)
			mesh.material_overlay.next_pass.set("shader_parameter/outline_color", Color.WHITE)
	
	for ch: ArenaCharacter in player.arena_manager.characters:
		if ch == player:
			continue
		
		var ch_screen_pos: Vector2 = player.camera.unproject_position(ch.global_position)
		var dist: float = ch_screen_pos.distance_squared_to(screen_center)
		if dist < closest_dist and player.camera.is_position_in_frustum(ch.global_position):
			closest_dist = dist
			closest_character = ch
			if closest_character != previous_closest:
				previous_closest = closest_character
	
	if closest_character != null:
		for mesh: MeshInstance3D in closest_character.meshes:
			mesh.material_overlay.set("shader_parameter/base_color", closest_character.character.albedo_color)
			mesh.material_overlay.next_pass.set("shader_parameter/outline_color", closest_character.character.albedo_color)
	
	player.velocity.x = player.move_dir.x * player.speed
	player.velocity.z = player.move_dir.z * player.speed

	player.move_and_slide()
	player.turn_to(player.move_dir)

##Runs when state is exited
func exit(player: ArenaCharacter) -> void:
	Engine.time_scale = 1.0
	player.camera_rig.zoom_cam(false)
	for character in player.arena_manager.characters:
		if character == player:
			continue
		for mesh: MeshInstance3D in character.meshes:
			mesh.material_overlay = null
	closest_character = null
	previous_closest = null
	var tween: Tween = player.get_tree().create_tween()
	tween.tween_property(scan_material, "shader_parameter/tint_strength", 0.0, 0.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
