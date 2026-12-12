extends MarginContainer
## An artist's row on a collection page: its cover in a frame beside its name,
## which turns to the board color while the row has focus.

const P = preload("../assets/palette.gd")

var _focused := false

func _ready() -> void:
	ThemeManager.theme_settings_updated.connect(_apply_colors)

func _apply_colors() -> void:
	_tint_name(P.accent_ink() if _focused else P.text())
	var style := $ArtistButtonContainer/Row/Frame.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		style.bg_color = P.frame()
		style.border_color = P.rule()

func setup_artist_record(record) -> void:
	$ArtistButtonContainer.show()
	%RecordArtistName.text = record.name
	%ArtistSummary.text = get_song_summary(record.music_records)
	_load_cover(Artwork.artist_image_path(record.asset_id))

func _load_cover(path) -> void:
	_apply_colors()
	var cover: TextureRect = %ArtistImage
	var fallback: TextureRect = %ArtistFallbackCover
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
	%RecordArtistName.add_theme_color_override("font_color", color)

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
