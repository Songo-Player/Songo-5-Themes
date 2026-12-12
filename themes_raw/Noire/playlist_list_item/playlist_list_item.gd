extends MarginContainer
## A playlist's row on a collection page: its cover as a little print,
## developed in black and white, beside its name. The row under focus shows
## the print in color and brightens the name.

const P = preload("../assets/palette.gd")
const SILVER = preload("../assets/silver_print.tres")

var _focused := false

func _ready() -> void:
	%PlaylistImage.material = SILVER
	ThemeManager.theme_settings_updated.connect(_apply_focus)

func setup_playlist_record(record) -> void:
	$PlaylistButtonContainer.show()
	%PlaylistName.text = record.name
	%PlaylistSummary.text = get_song_summary(record.music_records)
	_load_cover(record.img_path if record.img_path else "")

func _load_cover(path) -> void:
	_apply_focus()
	var cover: TextureRect = %PlaylistImage
	var fallback: TextureRect = %PlaylistFallbackCover
	fallback.get_parent().get_parent().show()
	cover.hide()
	if not path: return
	var loader = AsyncImageLoader.load_async(path)
	loader.image_loaded.connect(func(texture):
		if not is_instance_valid(cover): return
		cover.texture = texture
		cover.show()
		fallback.get_parent().get_parent().hide()
	)

func _on_button_focus_entered() -> void:
	_focused = true
	_apply_focus()

func _on_button_focus_exited() -> void:
	_focused = false
	_apply_focus()

func _apply_focus() -> void:
	%PlaylistName.add_theme_color_override("font_color", P.TEXT_BRIGHT if _focused else P.TEXT)
	# Under the spotlight, the print comes up in color.
	%PlaylistImage.material = null if _focused else SILVER

func get_song_summary(songs: Array) -> String:
	if songs.is_empty():
		return "NO EXHIBITS"
	var total_seconds := 0.0
	for song in songs:
		total_seconds += song.raw_length
	var hours := int(total_seconds / 3600)
	var minutes := int((int(total_seconds) % 3600) / 60)
	var duration := "%dH %02dM" % [hours, minutes] if hours > 0 else "%d MIN" % minutes
	return "%d EXHIBIT%s  /  %s" % [songs.size(), "" if songs.size() == 1 else "S", duration]
