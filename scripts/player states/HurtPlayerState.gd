extends BasePlayerState
class_name HurtPlayerState

var desired_velocity: Vector3

##Runs when state is entered
func enter(player: ArenaCharacter) -> void:
	desired_velocity = player.knockback_dir * player.character.knockback_strength
	player.anim_player.play("hurt")

##Runs a frame before update is called, allows for transitions
func transition(player: ArenaCharacter) -> void:
	if player.arena_manager.player_hp <= 0.0:
		player.change_state_to(States.player_states["death"])
		
	await player.anim_player.animation_finished
	if player.move_dir != Vector3.ZERO:
		player.change_state_to(States.player_states["move_arena"])
	player.change_state_to(States.player_states["idle_arena"])

##Runs during a state
func update(player: ArenaCharacter, delta: float) -> void:
	desired_velocity = desired_velocity.lerp(Vector3.ZERO, 8.0 * delta)
	
	player.velocity = desired_velocity
	
	player.move_and_slide()
	
	
##Runs when state is exited
func exit(player: ArenaCharacter) -> void:
	pass
