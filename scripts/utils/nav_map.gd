extends NavigationRegion2D

@export var auto_bake_on_ready: bool = true
@export var radius_agen: float = 6.0

func _ready() -> void:
	if not auto_bake_on_ready:
		return
	call_deferred("_bake_tertunda")

func _bake_tertunda() -> void:
	if not is_inside_tree() or navigation_polygon == null:
		return
	await get_tree().physics_frame
	if not is_inside_tree() or navigation_polygon == null:
		return
	await get_tree().physics_frame
	if not is_inside_tree() or navigation_polygon == null:
		return
	navigation_polygon.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	navigation_polygon.parsed_collision_mask = 1
	navigation_polygon.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	navigation_polygon.agent_radius = radius_agen
	bake_navigation_polygon(false)
