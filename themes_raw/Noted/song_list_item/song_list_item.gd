extends MarginContainer
## A song's row on a collection page, written on a ruled notebook line (the
## line and the highlighter mark on focus come from the theme's ListButton
## styles): a line of handwriting with the running time jotted at the end.

const P = preload("../assets/palette.gd")
const Squiggle = preload("../assets/squiggle.gd")

func _ready() -> void:
	for label in find_children("*", "Label", true, false):
		label.material = Squiggle.material(0.15)

func setup_music_record(record) -> void:
	$SongButtonContainer.show()
	if Controller.nav_label.has("Albums"):
		%SongName.text = record.get_title_with_track()
	else:
		%SongName.text = record.title
	%Duration.text = record.get_length_string()

func _on_button_focus_entered() -> void:
	%SongName.add_theme_color_override("font_color", P.PENCIL_DARK)

func _on_button_focus_exited() -> void:
	%SongName.add_theme_color_override("font_color", P.PENCIL)
