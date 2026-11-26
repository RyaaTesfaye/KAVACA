class_name Hurtbox

extends Area2D

signal kena_hit(damage_masuk:int, arah_serang:Vector2)

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	
func _on_area_entered(area):
	if area is Hitbox:
		kena_hit.emit(area.damage, area.global_position)
