extends ScrollContainer

@export var max_scroll: int = 916 #916
@export var direction: int = 0
@export var speed: int = 2
@onready var text: RichTextLabel = $HBoxContainer/RichTextLabel


func _ready() -> void:
	scroll_horizontal = 0

func _process(delta: float) -> void:
	if direction == 1:
		scroll_horizontal += speed
		if scroll_horizontal >= max_scroll:
			scroll_horizontal = 0
	elif direction == -1: 
		scroll_horizontal -= speed
		if scroll_horizontal <= 0:
			scroll_horizontal = max_scroll
