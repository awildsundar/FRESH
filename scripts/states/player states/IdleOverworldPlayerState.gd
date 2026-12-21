extends BasePlayerState
class_name IdleOverworldPlayerState

##Runs when state is entered
func enter(player: OverworldCharacter) -> void:
	player.anim_tree.set("parameters/locomotion speed/scale", 1.0)

##Runs a frame before update is called, allows for transitions
func transition(player: OverworldCharacter) -> void:
	if player.move_dir != Vector3.ZERO && player.can_move == true:
		player.change_state_to(States.player_states["move_overworld"])

##Runs during a state
func update(player: OverworldCharacter, delta: float) -> void:
	var current_blend: float = player.anim_tree.get("parameters/locomotion/blend_position")
	
	var target_blend: float = move_toward(current_blend, 0.0, delta * 4.0)
	
	player.anim_tree.set("parameters/locomotion/blend_position", target_blend)
	
	player.velocity.x = move_toward(player.velocity.x, 0, player.speed)
	player.velocity.z = move_toward(player.velocity.z, 0, player.speed)
	
	player.move_and_slide()
##Runs when state is exited
func exit(player: OverworldCharacter) -> void:
	pass
