extends Area3D
class_name Arena

@export var enemies: Array[EnemyResource]
@export var teleport_time: float = 3.0

@onready var detection_area: Area3D = $DetectionArea
@onready var detection_collision: CollisionShape3D = $DetectionArea/CollisionShape3D
@onready var icon: Sprite3D = $Sprite3D
@onready var overworld_manager: OverWorldManager = self.get_tree().current_scene

var default_position: Vector3

func _ready() -> void:
	var manager: OverWorldManager = get_manager()
	manager.enemy_locations.append(self)
	enable_interaction(false)
	default_position = global_position
	icon.modulate.a = 0.0
	detection_area.body_entered.connect(on_player_detected)
	detection_area.body_exited.connect(on_player_exited)
	body_entered.connect(on_player_entered)

func enable_interaction(toggle: bool) -> void:
	if toggle == true:
		get_collision_shape().disabled = false
		detection_collision.disabled = false
		self.show()
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(icon, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		hover_up()
	else:
		get_collision_shape().disabled = true
		detection_collision.disabled = true
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(icon, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await tween.finished
		self.hide()

func on_player_detected(body: Node3D) -> void:
	if body is OverworldCharacter:
		var tween: Tween = create_tween()
		tween.tween_property(self, "global_position", body.global_position + Vector3(0.0, 1.0, 0.0), 2.0)

func on_player_exited(body: Node3D) -> void:
	if body is OverworldCharacter:
		var tween: Tween = create_tween()
		tween.tween_property(self, "global_position", default_position, 2.0)

func on_player_entered(body: Node3D) -> void:
	if body is OverworldCharacter:
		if QuestManager.active_quest.quest_progression == 2:
			QuestManager.update_quest()
		if DataManager.arena_enemy_count.is_empty():
				DataManager.arena_enemy_count.set(1, enemies)
		else:
			if DataManager.arena_enemy_count.keys().back() <= DataManager.chain_limit:
				DataManager.arena_enemy_count.set(DataManager.arena_enemy_count.keys().back() + 1, enemies)
		overworld_manager.enemy_chain_timer.start(teleport_time)
		self.hide()
		await overworld_manager.enemy_chain_timer.timeout
		AudioManager.toggle_muffle(false)
		TransitionManager.load_scene(overworld_manager.arena_scene.resource_path, TransitionManager.LOADING_SCREEN_TYPE.BATTLE)

func hover_up() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(icon, "position", icon.position + Vector3(0, 0.5, 0), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(hover_down)

func hover_down() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(icon, "position", icon.position + Vector3(0, -0.5, 0), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(hover_up)

func get_manager() -> OverWorldManager:
	if self.get_tree().current_scene is OverWorldManager:
		return self.get_tree().current_scene
	return null

func get_collision_shape() -> CollisionShape3D:
	for child in get_children():
		if child is CollisionShape3D:
			return child
	return null
