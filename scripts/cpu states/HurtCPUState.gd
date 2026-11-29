extends BaseCPUState
class_name HurtCPUState

var desired_velocity: Vector3

##Runs when state is entered
func enter(cpu: ArenaCharacter) -> void:
	desired_velocity = cpu.knockback_dir * cpu.character.knockback_strength
	cpu.anim_player.play("hurt")

##Runs a frame before update is called, allows for transitions
func transition(cpu: ArenaCharacter) -> void:
	if cpu.arena_manager.player_hp <= 0.0:
		cpu.change_state_to(States.player_states["death"])
	await cpu.anim_player.animation_finished
	cpu.change_state_to(States.cpu_states["idle"])

##Runs during a state
func update(cpu: ArenaCharacter, delta: float) -> void:
	desired_velocity = desired_velocity.lerp(Vector3.ZERO, 8.0 * delta)
	
	cpu.velocity = desired_velocity
	
	cpu.move_and_slide()

##Runs when state is exited
func exit(cpu: ArenaCharacter) -> void:
	pass
