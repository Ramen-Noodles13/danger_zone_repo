extends Node

@export var button_hover_sfx: AudioStream
@export var button_click_sfx: AudioStream
@export var death_screen_soundtrack: AudioStream

@onready var restart_button: NinePatchRect = $RestartButton
@onready var menu_button: NinePatchRect = $MenuButton
@onready var time_score_label: RichTextLabel = $TimeScoreLabel
@onready var new_high_label: RichTextLabel = $NewHighLabel

func _ready() -> void:
	new_high_label.visible = false
	Global.new_highscore.connect(new_highscore)
	time_score_label.text = "[wave amp=10]Time: " + Global.time_formatted + "[/wave]"
	SoundManager.set_music_volume(0.5)
	SoundManager.play_music_at_volume(death_screen_soundtrack, 0.5, 1)
	var tween = create_tween().set_loops().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(restart_button, "offset_transform_position:y", -5.0, 1.0)
	tween.tween_property(restart_button, "offset_transform_position:y", 5.0, 1.0)
	tween.tween_property(menu_button, "offset_transform_position:y", -5.0, 1.0)
	tween.tween_property(menu_button, "offset_transform_position:y", 5.0, 1.0)

func _on_button_mouse_entered() -> void:
	SoundManager.play_sound(button_hover_sfx)
	
func _on_restart_button_pressed() -> void:
	SoundManager.play_sound(button_click_sfx)
	SoundManager.stop_music(1)
	await get_tree().create_timer(1).timeout
	Global.start_game()
	SceneTransition.change_scene("res://Scenes/main.tscn")


func _on_menu_button_pressed() -> void:
	SoundManager.play_sound(button_click_sfx)
	SoundManager.stop_music(1)
	await get_tree().create_timer(1).timeout
	SceneTransition.change_scene("res://Scenes/main_menu.tscn")
	
func new_highscore():
	new_high_label.visible = true
