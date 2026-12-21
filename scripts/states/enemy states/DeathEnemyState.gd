extends BaseEnemyState
class_name DeathEnemyState

##Runs when state is entered
func enter(enemy: Enemy) -> void:
	enemy.limit_area.monitoring = false
	
	enemy.anim_player.play("death")
	
	enemy.arena_manager.enemy_cash += enemy.enemy.cash
	
	enemy.arena_manager.enemies.erase(enemy)
	if enemy.arena_manager.enemies.is_empty():
		enemy.arena_manager.battle_won()

##Runs a frame before update is called, allows for transitions
func transition(enemy: Enemy) -> void:
	pass

##Runs during a state
func update(enemy: Enemy, delta: float) -> void:
	await enemy.anim_player.animation_finished
	if enemy.is_queued_for_deletion() == false:
		enemy.queue_free()

##Runs when state is exited
func exit(enemy: Enemy) -> void:
	pass
