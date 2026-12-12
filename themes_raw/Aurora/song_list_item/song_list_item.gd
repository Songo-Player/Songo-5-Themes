extends MarginContainer
## A song's row in a list, drawn over the host's own button, whose ListButton
## style is Aurora's: a full pill, filled with the accent when it has focus.
## The song's name and running time; the time brightens a step while the row
## is selected.

const P = preload("../assets/palette.gd")

var _focused := false

func _ready() -> void:
	ThemeManager.theme_settings_updated.connect(_apply_colors)

func _apply_colors() -> void:
	%Duration.add_theme_color_override("font_color", P.TEXT if _focused else P.TEXT_DIM)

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
	_apply_colors()

func _on_button_focus_exited() -> void:
	_focused = false
	_apply_colors()
