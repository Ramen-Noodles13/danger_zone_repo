extends CharacterBody2D

@export var max_health: int = 100
var health: int = max_health
@export var speed: int = 200
@export var acceleration: int = 1500
@export var friction: int = 100000
@export var dash_speed: int = 400
@export var dash_duration: float = 0.1
@export var dash_cooldown: float = 0.5
@export var knockback_strength: int = 700
@export var regen_rate: int = 10
@export var regen_interval: int = 5
@export var afterimage_freq: float = 0.05
@export var afterimage_lifetime: float = 1

@export var damage_sfx: AudioStream
@export var heal_sfx: AudioStream
@export var dash_sfx: AudioStream
@export var clank_sfx: AudioStream
@export var game_over_sfx: AudioStream

@onready var player_sprite: AnimatedSprite2D = $PlayerSprite
@onready var shield_sprite: Sprite2D = $ShieldSprite
@onready var damage_particles: GPUParticles2D = $DamageParticles
@onready var dash_timer: Timer = $DashTimer
@onready var cooldown_timer: Timer = $DashCooldownTimer
@onready var afterimage_timer: Timer = $AfterimageTimer
@onready var regen_timer: Timer = $RegenTimer

@onready var game_camera: Camera2D = $"../GameCamera"
@onready var collision_border: StaticBody2D = $"../Borders/CollisionBorder"
@onready var health_bar: TextureProgressBar = $"../CanvasLayer/Control/HealthBarBorder/HealthBar"
@onready var black_screen: CanvasLayer = $"../BlackScreen"

@onready var main: Node = $".."

var is_dashing: bool = false
var dash_direction: Vector2 = Vector2.ZERO
var is_invincible: bool = false

func _ready() -> void:
	shield_sprite.visible = false
	health_bar.max_value = max_health
	regen_timer.timeout.connect(heal_over_time)
	#is_invincible = true

func _physics_process(delta: float) -> void:
	
	var mouse_position = get_global_mouse_position()
	
	if mouse_position.x < global_position.x:
		player_sprite.flip_h = true 
	else:
		player_sprite.flip_h = false 
		
	if is_dashing:
		velocity = dash_direction * dash_speed
	else:
		handle_movement(delta)
	
	move_and_slide()
	
func handle_movement(delta):
	var direction = Vector2.ZERO
	
	if Input.is_action_pressed("move_up"):
		direction.y -= 1
	if Input.is_action_pressed("move_down"):
		direction.y += 1
	if Input.is_action_pressed("move_left"):
		direction.x -= 1
	if Input.is_action_pressed("move_right"):
		direction.x += 1

	direction = direction.normalized()

	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(direction * speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	if Input.is_action_just_pressed("dash") and not is_dashing and cooldown_timer.is_stopped():
		start_dash(direction)
		
func start_dash(direction: Vector2):
	if direction == Vector2.ZERO: 
		return
	is_dashing = true
	is_invincible = true
	shield_sprite.visible = true
	dash_direction = direction
	dash_timer.start(dash_duration)
	cooldown_timer.start(dash_cooldown)
	afterimage_timer.start(afterimage_freq)
	SoundManager.play_sound_with_pitch(dash_sfx, randf_range(1, 1.5))
	
func _on_dash_timer_timeout() -> void:
	afterimage_timer.stop()
	await get_tree().create_timer(0.3).timeout
	is_dashing = false
	is_invincible = false
	shield_sprite.visible = false
	
func _on_afterimage_timer_timeout() -> void:
	create_afterimage()
	
func create_afterimage():
	var afterimage = Sprite2D.new()
	#afterimage.texture = player_sprite.sprite_frames.get_frame_texture(player_sprite.animation, player_sprite.frame)
	afterimage.texture = shield_sprite
	afterimage.global_position = global_position
	afterimage.scale = player_sprite.scale
	afterimage.modulate = Color(0, 0, 0, 0.5)
	get_parent().add_child(afterimage)

	var tween = get_tree().create_tween()
	tween.tween_property(afterimage, "modulate", Color(255, 255, 255, 0), afterimage_lifetime)
	tween.tween_callback(afterimage.queue_free)
	
func take_damage(amount):
	if is_invincible || health <= 0: 
		return
	
	regen_timer.wait_time = regen_interval
	regen_timer.start()
	
	health -= amount
	health = max(health, 0) 
	health_bar.update_health(health)
	damage_particles.emitting = true
	var tween = get_tree().create_tween()
	main.glitch_filter.visible = true
	SoundManager.play_sound_with_pitch(damage_sfx, randf_range(1, 1.5))
	tween.tween_property(self, "modulate", Color(0.938, 0.065, 0.0, 1.0), 0.1)
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.1)
	await Global.screen_shake(game_camera, 3, 5)
	
	main.glitch_filter.visible = false
	
	if health <= 0:
		die()
	else: 
		await get_tree().create_timer(0.1).timeout

func apply_knockback():
	var knockback_direction = -self.velocity.normalized()
	velocity += knockback_direction * knockback_strength

func heal_over_time():
	if health < max_health:
		health += regen_rate
		SoundManager.play_sound_with_pitch(heal_sfx, randf_range(1.3, 1.5))
		if health > max_health:
			health = min(health, max_health)
	health_bar.update_health(health)

func die():
	Global.game_over()
	SoundManager.play_sound(game_over_sfx)
	SceneTransition.change_scene("res://Scenes/game_over_screen.tscn")
	#main.glitch_filter.visible = true
	#print("dead")
	#self.queue_free()
