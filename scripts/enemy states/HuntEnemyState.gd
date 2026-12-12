extends BaseEnemyState
class_name HuntEnemyState

##Runs when state is entered
func enter(enemy: Enemy) -> void:
	enemy.anim_player.play("run")

##Runs a frame before update is called, allows for transitions
func transition(enemy: Enemy) -> void:
	var current_target: Node3D = enemy.find_nearest_candidate()
	if current_target == null or is_instance_valid(current_target) == false:
		enemy.change_state_to(States.enemy_states["idle"])
		
	if enemy.enemy.ranged_enemy == false:
		if current_target != null && is_instance_valid(current_target):
			if enemy.limit_area.overlaps_body(current_target):
				enemy.change_state_to(States.enemy_states["attack"])
	else:
		if current_target != null && is_instance_valid(current_target):
			if enemy.ranged_limit_area.overlaps_body(current_target):
				enemy.change_state_to(States.enemy_states["attack"])

##Runs during a state
func update(enemy: Enemy, delta: float) -> void:
	var current_target: Node3D = enemy.find_nearest_candidate()
	if current_target != null && enemy.limit_area.has_overlapping_bodies() == false:
		var look_target: Vector2 = Vector2(current_target.global_position.x, current_target.global_position.z)
		var enemy_rot: Vector2 = Vector2(enemy.global_position.x, enemy.global_position.z)
		var dir: Vector2 = (look_target - enemy_rot)
		enemy.rotation.y = lerp_angle(enemy.rotation.y, atan2(dir.x, dir.y), 0.5)

		enemy.velocity = Vector3.ZERO
		enemy.nav_agent.target_position = current_target.global_position
		var next_point: Vector3 = enemy.nav_agent.get_next_path_position()
		enemy.velocity = (next_point - enemy.global_position).normalized() * enemy.speed
	
	enemy.move_and_slide()

##Runs when state is exited
func exit(enemy: Enemy) -> void:
	pass
