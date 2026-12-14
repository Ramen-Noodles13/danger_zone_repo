extends CharacterBody2D

@export var base_speed: int = randi_range(90, 100)
@export var base_attack_damage: int = 10

@export var die_sfx: AudioStream

@onready var player: CharacterBody2D = $"../Player"
@onready var enemy_sprite: Sprite2D = $EnemySprite
@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D

var speed: int = base_speed
var attack_damage: int = base_attack_damage

func _process(delta: float) -> void:
	await get_tree().create_timer(5).timeout
	nav_agent.radius = randi_range(0, 20)

func _physics_process(delta: float) -> void:
	move(delta)
	enemy_sprite.flip_h = (player.global_position.x < global_position.x)
	
func move(delta):
	var direction = to_local(nav_agent.get_next_path_position()).normalized()
	#var direction = (target.global_position - global_position).normalized()
	var desired_velocity = direction * speed
	var steering = (desired_velocity - velocity) * delta * 2.5
	velocity += steering
	move_and_slide()
	
	if nav_agent.avoidance_enabled:
		nav_agent.set_velocity(desired_velocity)
	else: 
		_on_navigation_agent_2d_velocity_computed(desired_velocity)
	
func make_path() -> void:
	nav_agent.target_position = player.global_position
	
func _on_path_timer_timeout() -> void:
	make_path()
	
func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	
func _on_enemy_hitbox_area_entered(area: Area2D) -> void:
	if area.name == "PlayerHitbox": 
		area.get_parent().take_damage(attack_damage)
	if area.name == "DashHitbox":
		if player.is_dashing == true: 
			die()
	
func die():
	get_parent().current_entity_count -= 1
	speed = 0
	attack_damage = 0
	Global.shake(self, 5, 3)
	SoundManager.play_ui_sound(die_sfx)
	var tween = get_tree().create_tween()
	var tween2 = get_tree().create_tween()
	tween.tween_property(self, "modulate", Color(255.014, 255.014, 255.014, 0.0), 0.2)
	tween2.tween_property(enemy_sprite, "scale", Vector2(1.5, 1.5), 0.2)
	await tween.finished
	queue_free()
