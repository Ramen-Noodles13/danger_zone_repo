extends Node

@export var button_hover_sfx: AudioStream
@export var button_click_sfx: AudioStream
@export var game_start_sfx: AudioStream
@export var title_screen_soundtrack: AudioStream

@onready var play_button: NinePatchRect = $Control/PlayButton
@onready var highscore_label: RichTextLabel = $HighscoreLabel

func _ready() -> void:
	if Global.highscore > 0:
		highscore_label.text = "[rainbow freq=0.2][shake rate=20, level=7
][wave amp=50]BEST TIME: " + Global.format_time(Global.highscore) + "[/wave][/shake][/rainbow]"
		highscore_label.visible = true
	else:
		highscore_label.visible = false
	SoundManager.set_music_volume(0.5)
	SoundManager.play_music_at_volume(title_screen_soundtrack, 0.5, 1)
	var tween = create_tween().set_loops().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(play_button, "offset_transform_position:y", -5.0, 1.0)
	tween.tween_property(play_button, "offset_transform_position:y", 5.0, 1.0)

func _on_button_mouse_entered() -> void:
	SoundManager.play_sound(button_hover_sfx)
	
func _on_button_pressed() -> void:
	SoundManager.play_sound(button_click_sfx)
	SoundManager.stop_music(1)
	await get_tree().create_timer(1).timeout
	SoundManager.play_sound(game_start_sfx)
	Global.start_game()
	SceneTransition.change_scene("res://Scenes/main.tscn")
	
	
