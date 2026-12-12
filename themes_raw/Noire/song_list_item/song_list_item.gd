extends MarginContainer
## A song's row on a collection page: a typed index line, the title dotted
## across to its running time. Under focus the title brightens and the time
## takes the accent.

const P = preload("../assets/palette.gd")

var _focused := false

func _ready() -> void:
	ThemeManager.theme_settings_updated.connect(_apply_focus)

func setup_music_record(record) -> void:
	$SongButtonContainer.show()
	if Controller.nav_label.has("Albums"):
		%SongName.text = record.get_title_with_track()
	else:
		%SongName.text = record.title
	%Duration.text = record.get_length_string()
	%Leader.refresh()
	_apply_focus()

func _on_button_focus_entered() -> void:
	_focused = true
	_apply_focus()

func _on_button_focus_exited() -> void:
	_focused = false
	_apply_focus()

func _apply_focus() -> void:
	%SongName.add_theme_color_override("font_color", P.TEXT_BRIGHT if _focused else P.TEXT)
	if _focused: %Duration.add_theme_color_override("font_color", P.accent_ink())
	else: %Duration.remove_theme_color_override("font_color")
