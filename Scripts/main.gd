extends Node

@export var crank_cooldown: int = 30
@export var spawn_cooldown: float = randf_range(3, 5)
@export var max_entity_count: int = 10

@export var game_soundtrack: AudioStream
@export var crank_sfx: AudioStream

@onready var game_camera: Camera2D = $GameCamera
@onready var player: CharacterBody2D = $Player
@onready var time_label: RichTextLabel = $CanvasLayer/Control/TimeLabel
@onready var crank_label: RichTextLabel = $CanvasLayer/Control/CrankLabel
@onready var spawn_timer: Timer = $SpawnTimer
@onready var crank_timer: Timer = $CrankTimer
@onready var glitch_filter: ColorRect = $CanvasLayer/Control/Glitch

var crank_level: int = 1
var current_entity_count: int = 0

func _ready() -> void:
	SoundManager.play_music(game_soundtrack, 1)
	Global.game_started.connect(start_cranking)
	crank_timer.start(crank_cooldown)
	spawn_timer.start(spawn_cooldown)
	glitch_filter.visible = false
	crank_label.bbcode_text = "[shake rate=20, level=" + str(crank_level) + "]CRANK: " + str(crank_level) + "[/shake]"


func _process(delta: float) -> void:
	time_label.text = Global.time_formatted
	
func start_cranking():
	if crank_level <= 2:
		spawn_enemies(1, 0.75, 2) 
		spawn_bullets(1, 1, 1)
		spawn_lasers(3, 0.5, 1)
		#await get_tree().create_timer(2).timeout
	elif crank_level > 2 and crank_level <= 4: 
		spawn_enemies(2, 1, 2)
		spawn_bullets(3, 1.5, 1)
		spawn_lasers(3, 0.4, 1)
		#await get_tree().create_timer(2).timeout
	elif crank_level > 4 and crank_level <= 6:
		spawn_cooldown = randf_range(3, 4)
		spawn_enemies(3, 1.5, 1)
		spawn_bullets(3, 1.5, 0.5)
		spawn_lasers(3, 0.3, 0.5)
		#await get_tree().create_timer(2).timeout
	elif crank_level > 6 and crank_level <= 8:
		spawn_cooldown = randf_range(2, 4)
		spawn_enemies(4, 2, 1)
		spawn_bullets(4, 1.5, 0.3)
		spawn_lasers(5, 0.2, 0.3)
		#await get_tree().create_timer(1).timeout
	elif crank_level > 8 and crank_level <= 10:
		spawn_cooldown = randf_range(1, 3)
		spawn_enemies(4, 2, 1)
		spawn_bullets(4, 1.5, 0.3)
		spawn_lasers(5, 0.2, 0.3)
		#await get_tree().create_timer(1).timeout
	elif crank_level == 11:
		spawn_cooldown = randf_range(1, 2)
		spawn_enemies(4, 2.5, 0.5)
		spawn_bullets(5, randf_range(1.5, 2), 0.2)
		spawn_lasers(5, randf_range(0.1, 0.2), 0.3)
		#await get_tree().create_timer(1).timeout
			
	
func _on_kill_zone_area_entered(area: Area2D) -> void:
	if area.name == "PlayerHitbox":
		area.get_parent().take_damage(10 * Global.damage_multiplier)
		area.get_parent().apply_knockback()
		
func spawn_enemies(amount, speed_multiplier, spawn_delay):  
	var spawn_points = get_tree().get_nodes_in_group("spawn_points")
	for i in range(amount):
		if spawn_points.size() > 0:
			var spawn_point = spawn_points.pick_random()
			spawn_point.spawn_enemy(speed_multiplier) 
			current_entity_count += 1
			await get_tree().create_timer(spawn_delay).timeout

func spawn_bullets(amount, speed_multiplier, spawn_delay):  
	var spawn_points = get_tree().get_nodes_in_group("spawn_points")
	for i in range(amount):
		if spawn_points.size() > 0:
			var spawn_point = spawn_points.pick_random()
			spawn_point.spawn_bullet(speed_multiplier) 
			current_entity_count += 1
			await get_tree().create_timer(spawn_delay).timeout
			
func spawn_lasers(amount, spawn_delay, fire_speed):
	var spawn_points = get_tree().get_nodes_in_group("spawn_points")
	for i in range(amount):
		if spawn_points.size() > 0:
			var spawn_point = spawn_points.pick_random()
			spawn_point.spawn_laser(fire_speed) 
			current_entity_count += 1
			await get_tree().create_timer(spawn_delay).timeout

func _on_crank_timer_timeout() -> void:
	if crank_level < 11:
		SoundManager.play_sound(crank_sfx)
		crank_level += 1
		max_entity_count += 5
		Global.shake(crank_label, 5, 1)
		await Global.screen_shake(game_camera, 5, 20)
	crank_label.bbcode_text = "[shake rate=20, level=" + str(crank_level*2) + "]CRANK: " + str(crank_level) + "[/shake]"
	start_cranking()
	crank_timer.start(crank_cooldown)


func _on_spawn_timer_timeout() -> void:
	if current_entity_count < max_entity_count:
		start_cranking()
	spawn_timer.start(spawn_cooldown)
