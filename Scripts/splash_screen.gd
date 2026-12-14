extends Control

@onready var fade: ColorRect = $Fade

func _ready() -> void:
	fade.visible = true
	var tween = get_tree().create_tween()
	tween.tween_property(fade, "self_modulate", Color(0.0, 0.0, 0.0, 0.0), 1)
