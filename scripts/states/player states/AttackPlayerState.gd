extends BasePlayerState
class_name AttackPlayerState

var consume_timer := 0.0
var buffer_timer := 0.0
var basic_atk_count: int = 0

var rest_timer: SceneTreeTimer

##Runs when state is entered
func enter(player: ArenaCharacter) -> void:
	player.is_attacking = true
	player.animation_cancel_timer.start(player.animation_cancel_time)
	player.atk_count += 1
	
	if player.atk_buffer != []:
		play_attack_animation(player)
	
	snap_player(player)
	

##Runs a frame before update is called, allows for transitions
func transition(player: ArenaCharacter) -> void:
	if player.animation_cancel_timer.time_left > 0.0:
		if Input.is_action_just_pressed("block") or Input.is_action_just_pressed("dodge"):
			player.change_state_to(States.player_states["idle_arena"])
	
	if player.atk_buffer == []:
		await player.anim_player.animation_finished
		player.change_state_to(States.player_states["idle_arena"])

##Runs during a state
func update(player: ArenaCharacter, delta: float) -> void:
	consume_timer += delta
	buffer_timer += delta
	
	if player.camera_rig.locked_on == true:
		snap_player(player)
	
	if player.character.ranged_character == false:
		if player.hitbox.enabled:
			if player.hitbox.is_colliding():
				var body: Object = player.hitbox.get_collider(0)
				if body is Enemy:
					body.hurt(player, player.atk * player.arena_manager.synergy_combo_mult)
					if player.atk_count >= player.max_buffer_size:
						body.start_synergy_combo()
						player.atk_count = 0
					player.hitbox.enabled = false
	
	if consume_timer > player.anim_player.current_animation_length - player.anim_duration:
		if player.atk_buffer != []:
			play_attack_animation(player)
		consume_timer = 0.0
	
	if buffer_timer > player.buffer_duration:
		player.buffer_input = false

func play_attack_animation(player: ArenaCharacter) -> void:
	var action: InputEvent = player.atk_buffer.pop_front()
	
	if action.is_action("basic_attack"):
		basic_atk_count += 1
		if basic_atk_count >= 2:
			player.anim_player.play("punch2")
			basic_atk_count = 0
		else:
			player.anim_player.play("punch1")
	
	if player.character.ranged_character == true:
		player.instanced_projectile = player.projectile.instantiate()
		player.instanced_projectile.attacker = player
		player.add_child(player.instanced_projectile)
		player.instanced_projectile.global_position = player.projectile_pos.global_position
		player.instanced_projectile.global_basis = player.projectile_pos.global_basis

##Runs when state is exited
func exit(player: ArenaCharacter) -> void:
	consume_timer = 0.0
	buffer_timer = 0.0
	player.is_attacking = false
	player.buffer_input = true
	basic_atk_count = 0
	player.atk_buffer = []

func snap_player(player: ArenaCharacter) -> void:
	var enemy: Enemy
	
	if player.camera_rig.locked_on == true:
		if player.camera_rig.current_target != null && is_instance_valid(player.camera_rig.current_target):
			enemy = player.camera_rig.current_target
	else:
		enemy = player.find_nearest_candidate(0, player.character.attack_distance)
	
	if enemy != null:
		if player.camera.is_position_in_frustum(enemy.global_position):
			if enemy.ranged_snap_area.overlaps_body(player):
				if player.character.ranged_character == true:
					player.look_at(enemy.global_position, Vector3.UP, true)

			if enemy.melee_snap_area.overlaps_body(player):
				if player.character.ranged_character == false:
					var to_enemy: Vector3 = (player.global_position - enemy.global_position).normalized()
					var forward: Vector3 = -player.global_transform.basis.z.normalized()
					var dot_product: float = forward.dot(to_enemy)
					
					if dot_product > player.snap_angle:
						var direction_to_enemy: Vector3 = (player.global_position - enemy.global_position).normalized()
						var closest_point: Vector3 = enemy.global_position + (direction_to_enemy * enemy.hurtbox.shape.radius * 2)
						player.global_position = closest_point
						player.look_at(enemy.global_position, Vector3.UP, true)
