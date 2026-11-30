extends StaticBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	anim.play("mati")

func nyalakan() -> void:
	anim.play("hidup")
