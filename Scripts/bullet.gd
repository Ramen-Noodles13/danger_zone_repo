extends Area2D

@export var base_speed: float = 2
@export var attack_damage: int = 10
@export var lifetime: float = 10.0

@export var shoot_sfx: AudioStream

@onready var bullet_sprite: Sprite2D = $BulletSprite
@onready var trail: GPUParticles2D = $Trail
@onready var explode: GPUParticles2D = $Explode

@onready var player: CharacterBody2D = $"../Player"

var direction: Vector2
var speed: int = base_speed

func _ready() -> void:
	direction = (player.global_position - global_position).normalized()
	SoundManager.play_sound_with_pitch(shoot_sfx, randf_range(1, 1.5))
	await get_tree().create_timer(lifetime).timeout
	destroy()
	
func _physics_process(delta: float) -> void:
	#direction = (player.global_position - global_position).normalized()
	position += direction * speed

func _on_area_entered(area: Area2D) -> void:
	if area.name == "PlayerHitbox": 
		area.get_parent().take_damage(attack_damage)
		destroy()
	if area.name == "DashHitbox":
		if player.is_dashing == true: 
			destroy()

func destroy():
	get_parent().current_entity_count -= 1
	bullet_sprite.visible = false
	trail.emitting = false
	explode.emitting = true
	await explode.finished
	queue_free()
