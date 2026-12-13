extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	self.visible = false
	await get_tree().create_timer(3).timeout
	change_scene("res://Scenes/main_menu.tscn")

func change_scene(target: String) -> void:
	animation_player.play("load")
	self.visible = true
	await animation_player.animation_finished
	get_tree().change_scene_to_file(target)
	#await get_tree().create_timer(1).timeout
	animation_player.play_backwards("load")
	await animation_player.animation_finished
	self.visible = false
