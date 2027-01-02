@tool
extends MarginContainer

@onready var path_coord = %PathCoord

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func setup(bg_color: Color, label, font_color, route):
	%bgPanel.self_modulate = bg_color
	%Label.modulate = font_color
	%Label.text = label.to_upper()
	if route.is_valid():
		$Button.pressed.connect(route)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
