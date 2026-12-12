extends BaseEnemyState
class_name AttackEnemyState

var current_target: ArenaCharacter

##Runs when state is entered
func enter(enemy: Enemy) -> void:
	current_target = enemy.find_nearest_candidate()
	var look_target: Vector2 = Vector2(current_target.global_position.x, current_target.global_position.z)
	var enemy_rot: Vector2 = Vector2(enemy.global_position.x, enemy.global_position.z)
	var dir: Vector2 = (look_target - enemy_rot)
	enemy.rotation.y = lerp_angle(enemy.rotation.y, atan2(dir.x, dir.y), 0.5)
	enemy.anim_player.play("kick1")
	
	if enemy.enemy.ranged_enemy == true:
		enemy.instanced_projectile = enemy.projectile.instantiate()
		enemy.instanced_projectile.attacker = enemy
		enemy.add_child(enemy.instanced_projectile)
		enemy.instanced_projectile.global_position = enemy.projectile_pos.global_position
		enemy.instanced_projectile.global_basis = enemy.projectile_pos.global_basis

##Runs a frame before update is called, allows for transitions
func transition(enemy: Enemy) -> void:
	await enemy.anim_player.animation_finished
	
	enemy.anim_player.play("idle")
	
	await enemy.get_tree().create_timer(enemy.enemy.rest_time).timeout
	if is_instance_valid(enemy):
		if enemy.combo >= enemy.enemy.max_combo - 1:
			enemy.combo = 0
			if enemy.enemy.ranged_enemy == false:
				enemy.change_state_to(States.enemy_states["back_away"])
			else:
				if enemy.limit_area.overlaps_body(current_target):
					enemy.change_state_to(States.enemy_states["back_away"])
				else:
					enemy.change_state_to(States.enemy_states["circle"])
			
		if enemy.enemy.ranged_enemy == false:
			if enemy.state != States.enemy_states["back_away"]:
				enemy.change_state_to(States.enemy_states["hunt"])
		else:
			if enemy.limit_area.overlaps_body(current_target):
				enemy.change_state_to(States.enemy_states["back_away"])
			else:
				enemy.change_state_to(States.enemy_states["circle"])

##Runs during a state
func update(enemy: Enemy, delta: float) -> void:
	if is_instance_valid(enemy):
		if enemy.enemy.ranged_enemy == false:
			if enemy.hitbox.enabled:
				if enemy.hitbox.is_colliding():
					var body: Object = enemy.hitbox.get_collider(0)
					if body is ArenaCharacter:
						body.hurt(enemy, enemy.atk)
						enemy.hitbox.enabled = false

##Runs when state is exited
func exit(enemy: Enemy) -> void:
	enemy.combo += 1
