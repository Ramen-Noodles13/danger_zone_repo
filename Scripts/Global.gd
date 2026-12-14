extends Node

@export var damage_multiplier: int = 1
@export var score_multiplier: int = 1

var game_running: bool = false
var time_elapsed: float = 0.0
var time_formatted: String = "00:00.00"
var highscore: float

var original_camera_pos: Vector2 = Vector2(320, 180)

signal game_started
signal new_highscore

func _ready() -> void:
	SoundManager.set_default_music_bus("Music")
	SoundManager.set_default_sound_bus("SFX")
	SoundManager.set_default_ui_sound_bus("UI")

func start_game(): 
	time_elapsed = 0
	time_formatted = format_time(time_elapsed)
	await get_tree().create_timer(5).timeout
	game_running = true
	game_started.emit()

func _process(delta: float) -> void:
	if game_running:
		time_elapsed += delta
		time_formatted = format_time(time_elapsed)
	#if Input.is_action_just_pressed("pause"):
		#Engine.time_scale = 0
	#if Input.is_action_just_pressed("normal_speed"):
		#Engine.time_scale = 1
	#if Input.is_action_just_pressed("0.5_times_speed"):
		#Engine.time_scale = 0.5
	#if Input.is_action_just_pressed("2_times_speed"):
		#Engine.time_scale = 2
	#if Input.is_action_just_pressed("4_times_speed"):
		#Engine.time_scale = 4
	#if Input.is_action_just_pressed("10_times_speed"):
		#Engine.time_scale = 10

func format_time(time: float) -> String:
	var minutes: float = (time / 60)
	var seconds: float = (fmod(time, 60))
	var milliseconds: float = (fmod(time, 1) * 1000)
	return "%02d:%02d[font_size=16].%03d[/font_size]" % [minutes, seconds, milliseconds]

func game_over():
	game_running = false
	if time_elapsed > highscore: 
		highscore = time_elapsed
		await get_tree().create_timer(3).timeout
		new_highscore.emit()
		print("new high")

func shake(object, intensity: float, duration: float):
	var original_pos = object.global_position
	for i in duration: 
		var shake_amount = Vector2(randf_range(-intensity, intensity), randf_range(0, intensity))
		object.position += shake_amount
		await get_tree().create_timer(0.03).timeout
		object.position = original_pos

func screen_shake(camera: Camera2D, intensity: float, duration: float):
	for i in duration: 
		var shake_amount = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		camera.position += shake_amount
		await get_tree().create_timer(0.05).timeout
		camera.position = original_camera_pos
		
	camera.position = original_camera_pos
