extends MarginContainer
## A playlist's row on a collection page: its cover in a frame beside its name,
## which turns to the board color while the row has focus.

const P = preload("../assets/palette.gd")

var _focused := false

func _ready() -> void:
	ThemeManager.theme_settings_updated.connect(_apply_colors)

func _apply_colors() -> void:
	_tint_name(P.accent_ink() if _focused else P.text())
	var style := $PlaylistButtonContainer/Row/Frame.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		style.bg_color = P.frame()
		style.border_color = P.rule()

func setup_playlist_record(record) -> void:
	$PlaylistButtonContainer.show()
	%PlaylistName.text = record.name
	%PlaylistSummary.text = get_song_summary(record.music_records)
	_load_cover(record.img_path if record.img_path else "")

func _load_cover(path) -> void:
	_apply_colors()
	var cover: TextureRect = %PlaylistImage
	var fallback: TextureRect = %PlaylistFallbackCover
	fallback.modulate = P.text_dim()
	fallback.show()
	cover.hide()
	if not path: return
	var loader = AsyncImageLoader.load_async(path)
	loader.image_loaded.connect(func(texture):
		if not is_instance_valid(cover): return
		cover.texture = texture
		cover.show()
		fallback.hide()
	)

func _on_button_focus_entered() -> void:
	_focused = true
	_tint_name(P.accent_ink())

func _on_button_focus_exited() -> void:
	_focused = false
	_tint_name(P.text())

func _tint_name(color: Color) -> void:
	%PlaylistName.add_theme_color_override("font_color", color)

func get_song_summary(songs: Array) -> String:
	if songs.is_empty():
		return "NO SERVICES"
	var total_seconds := 0.0
	for song in songs:
		total_seconds += song.raw_length
	var hours := int(total_seconds / 3600)
	var minutes := int((int(total_seconds) % 3600) / 60)
	var duration := "%dH %02dM" % [hours, minutes] if hours > 0 else "%dM" % minutes
	return "%d STOP%s  ·  %s" % [songs.size(), "" if songs.size() == 1 else "S", duration]
