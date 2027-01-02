extends Line2D

@export var scroll_speed := 150.0   # match your background, in pixels/second
@export var trail_length := 200.0   # in pixels
@export_range(0.0, 1.0) var smoothing := 0.25
@export var smoothing_passes := 1

@onready var engine: Control = get_parent()

func _ready() -> void:
	top_level = true  # points stay independent of the ship
	z_index = 5
	global_position = Vector2.ZERO
	clear_points()

func _process(delta: float) -> void:
	# Scroll existing points left
	for i in get_point_count():
		set_point_position(i, get_point_position(i) + Vector2.LEFT * scroll_speed * delta)

	# Add a new point at the engine
	add_point(engine.global_position)

	# Remove points that are past the trail length
	while get_point_count() > 0 and get_point_position(0).x < engine.global_position.x - trail_length:
		remove_point(0)

	# Smooth everything except the two end points
	for p in smoothing_passes:
		for i in range(1, get_point_count() - 1):
			var point := get_point_position(i)
			var average_y := (get_point_position(i - 1).y + get_point_position(i + 1).y) / 2.0
			point.y = lerpf(point.y, average_y, smoothing)
			set_point_position(i, point)
