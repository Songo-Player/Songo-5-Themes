@tool
extends TextureRect
var scroll_speed := 0.25
var offset := 0.0

func _process(delta: float) -> void:
	offset = fposmod(offset + scroll_speed * delta, 1.0)
	material.set_shader_parameter("scroll_offset", offset)
