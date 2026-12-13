extends TextureProgressBar

var target_value: float

func _ready():
	target_value = value

func update_health(current_hp):
	target_value = current_hp
	var tween = get_tree().create_tween()
	var tween2 = get_tree().create_tween()
	tween.tween_property(self, "value", target_value, 0.5).set_trans(Tween.TRANS_SINE)
	if value > current_hp:
		tween2.tween_property(self, "modulate", Color(1.0, 0.0, 0.0, 1.0), 0.1).set_trans(Tween.TRANS_SINE)
		tween2.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.5).set_trans(Tween.TRANS_SINE)
	elif value < current_hp:
		tween2.tween_property(self, "modulate", Color(0.0, 1.0, 0.0, 1.0), 0.1).set_trans(Tween.TRANS_SINE)
		tween2.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.5).set_trans(Tween.TRANS_SINE)
	await tween.finished
