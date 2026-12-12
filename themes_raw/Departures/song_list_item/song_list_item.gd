extends MarginContainer
## A song's row on a collection page, read like a timetable line, with the
## running time where the departure time would be. The name turns to the
## board color while the row has focus.

const P = preload("../assets/palette.gd")

var _focused := false

func _ready() -> void:
	ThemeManager.theme_settings_updated.connect(_apply_colors)

func _apply_colors() -> void:
	%Duration.add_theme_color_override("font_color", P.accent_ink())
	_tint_name(P.accent_ink() if _focused else P.text())

func setup_music_record(record) -> void:
	$SongButtonContainer.show()
	if Controller.nav_label.has("Albums"):
		%SongName.text = record.get_title_with_track()
	else:
		%SongName.text = record.title
	%Duration.text = record.get_length_string()
	_apply_colors()

func _on_button_focus_entered() -> void:
	_focused = true
	_tint_name(P.accent_ink())

func _on_button_focus_exited() -> void:
	_focused = false
	_tint_name(P.text())

func _tint_name(color: Color) -> void:
	%SongName.add_theme_color_override("font_color", color)
