extends Node3D
class_name ProjectileManager

@export var mesh: Node3D
@export var hitbox: Area3D
@export var counter_box: Area3D

var attacker

var initial_position: Vector3

func _ready() -> void:
	initial_position = self.global_position
	hitbox.body_entered.connect(enemy_hit)

func _physics_process(delta: float) -> void:
	if attacker is ArenaCharacter:
		position += transform.basis * Vector3(0, 0, attacker.character.projectile_speed) * delta
		if self.global_position.z - initial_position.z >= attacker.character.attack_distance:
			self.queue_free()
	else:
		position += transform.basis * Vector3(0, 0, attacker.enemy.projectile_speed) * delta
		if self.global_position.z - initial_position.z >= attacker.enemy.attack_distance:
			self.queue_free()

func enemy_hit(body: Node3D) -> void:
	if attacker is ArenaCharacter:
		if body is Enemy:
			body.hurt(attacker, attacker.atk)
			if attacker.in_control == true:
				if attacker.atk_count >= attacker.max_buffer_size:
					body.start_synergy_combo()
					attacker.atk_count = 0
			self.queue_free()
	elif attacker is Enemy:
		if body is ArenaCharacter:
			body.hurt(attacker, attacker.atk)
			self.queue_free()
