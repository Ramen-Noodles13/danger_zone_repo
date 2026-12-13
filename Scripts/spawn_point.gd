extends Marker2D

@export var enemy_scene: PackedScene = preload("res://Scenes/enemy.tscn")
@export var bullet_scene: PackedScene = preload("res://Scenes/bullet.tscn")
@export var laser_scene: PackedScene = preload("res://Scenes/laser.tscn")

@onready var player: CharacterBody2D = $"../../Player"

func spawn_enemy(spd_mult):
	if enemy_scene:
		var enemy = enemy_scene.instantiate()
		enemy.global_position = global_position 
		enemy.speed = enemy.base_speed * spd_mult
		enemy.attack_damage = enemy.base_attack_damage * Global.damage_multiplier
		get_tree().current_scene.add_child(enemy) 

func spawn_bullet(spd_mult):
	if bullet_scene: 
		var bullet = bullet_scene.instantiate()
		bullet.global_position = global_position
		bullet.speed = bullet.base_speed * spd_mult
		get_tree().current_scene.add_child(bullet)

func spawn_laser(fire_spd):
	if laser_scene: 
		var laser = laser_scene.instantiate()
		laser.global_position = player.global_position
		laser.delay = fire_spd
		get_tree().current_scene.add_child(laser)
