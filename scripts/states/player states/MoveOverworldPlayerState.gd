extends BasePlayerState
class_name MoveOverworldPlayerState

##Runs when state is entered
func enter(player: OverworldCharacter) -> void:
	player.anim_tree.set("parameters/locomotion speed/scale", 1.5)

##Runs a frame before update is called, allows for transitions
func transition(player: OverworldCharacter) -> void:
	if player.move_dir == Vector3.ZERO:
		player.change_state_to(States.player_states["idle_overworld"])

##Runs during a state
func update(player: OverworldCharacter, delta: float) -> void:
	var current_blend: float = player.anim_tree.get("parameters/locomotion/blend_position")
	
	var target_blend: float = move_toward(current_blend, 1.0, delta * 4.0)
	
	player.anim_tree.set("parameters/locomotion/blend_position", target_blend)
	
	player.velocity.x = player.move_dir.x * 4.0
	player.velocity.z = player.move_dir.z * 4.0
	
	player.move_and_slide()
	player.turn_to(player.move_dir)

##Runs when state is exited
func exit(player: OverworldCharacter) -> void:
	pass
