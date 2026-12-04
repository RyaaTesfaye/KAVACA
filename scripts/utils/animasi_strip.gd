extends Sprite2D

@export var fps: float = 8.0
@export var acak_frame_awal: bool = true

var waktu: float = 0.0
var offset_frame: int = 0

func _ready() -> void:
	if acak_frame_awal and hframes > 1:
		offset_frame = frame if frame > 0 else randi() % hframes

func _process(delta: float) -> void:
	if hframes <= 1 or fps <= 0.0:
		return
	waktu += delta
	frame = (offset_frame + int(waktu * fps)) % hframes
