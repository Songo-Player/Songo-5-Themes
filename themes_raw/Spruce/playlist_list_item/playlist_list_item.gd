extends MarginContainer
## A playlist's row in a list, drawn over the host's own button (whose
## ListButton style gives spruce's selection: a dark fill with a colored
## edge). Its cover sits in a rounded frame beside its name and a second
## line, which brightens a step while the row is selected.

const P = preload("../assets/palette.gd")

var _focused := false

func _ready() -> void:
	ThemeManager.theme_settings_updated.connect(_apply_colors)

func _apply_colors() -> void:
	%PlaylistSummary.add_theme_color_override("font_color", P.TEXT if _focused else P.GRAY)
	%PlaylistFallbackCover.modulate = P.YELLOW if _focused else P.GRAY

func setup_playlist_record(record) -> void:
	$PlaylistButtonContainer.show()
	%PlaylistName.text = record.name
	%PlaylistSummary.text = get_song_summary(record.music_records)
	_load_cover(record.img_path if record.img_path else "")

func _load_cover(path) -> void:
	_apply_colors()
	var cover: TextureRect = %PlaylistImage
	var fallback: TextureRect = %PlaylistFallbackCover
	fallback.get_parent().show()
	cover.hide()
	if not path: return
	var loader = AsyncImageLoader.load_async(path)
	loader.image_loaded.connect(func(texture):
		if not is_instance_valid(cover): return
		cover.texture = texture
		cover.show()
		fallback.get_parent().hide()
	)

func _on_button_focus_entered() -> void:
	_focused = true
	_apply_colors()

func _on_button_focus_exited() -> void:
	_focused = false
	_apply_colors()

func get_song_summary(songs: Array) -> String:
	if songs.is_empty():
		return "No songs"
	var total_seconds := 0.0
	for song in songs:
		total_seconds += song.raw_length
	var hours := int(total_seconds / 3600)
	var minutes := int((int(total_seconds) % 3600) / 60)
	var duration := "%dh %02dm" % [hours, minutes] if hours > 0 else "%dm" % minutes
	return "%d song%s  ·  %s" % [songs.size(), "" if songs.size() == 1 else "s", duration]
