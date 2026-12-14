extends Area2D

@export var attack_damage: int = 10
@export var base_delay: float = 1.0

@export var indicator_sfx: AudioStream
@export var laser_sfx: AudioStream

@onready var player: CharacterBody2D = $"../Player"
@onready var laser: Line2D = $LaserSprite
@onready var inner_laser: Line2D = $InnerLaserSprite

var angle: float = randf_range(0, 360)
var delay: float = base_delay
var spinny: bool = false

func _ready() -> void:
	if get_parent().crank_level > 6: 
		spinny = true
	
	laser.width = 2
	inner_laser.width = 0
	self.rotation_degrees = angle
	
	SoundManager.play_sound_with_pitch(indicator_sfx, randf_range(1, 2))
	
	if spinny: 
		var tween3 = get_tree().create_tween()
		tween3.tween_property(self, "rotation_degrees", angle + randi_range(15, 30), randf_range(0.5, 1)).set_trans(Tween.TRANS_SINE)
	
	await get_tree().create_timer(delay).timeout
	
	var tween1 = get_tree().create_tween()
	var tween2 = get_tree().create_tween()
	tween1.tween_property(laser, "width", 20, 0.1)
	player_hit_check()
	SoundManager.play_sound_with_pitch(laser_sfx, randf_range(1.5, 2.0))
	tween1.tween_property(laser, "width", 0, 0.5).set_ease(Tween.EASE_OUT)
	tween2.tween_property(inner_laser, "width", 10, 0.1)
	tween2.tween_property(inner_laser, "width", 0, 0.5).set_ease(Tween.EASE_OUT)
	
	await get_tree().create_timer(1).timeout
	
	destroy()

func player_hit_check():
	var overlapping = self.get_overlapping_areas()
	for area in overlapping:
		if area.name == "PlayerHitbox":
			area.get_parent().take_damage(attack_damage)
			
func destroy():
	get_parent().current_entity_count -= 1
	queue_free()
