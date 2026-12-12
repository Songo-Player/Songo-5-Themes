extends MarginContainer
## An album's row in a list, drawn over the host's own button (whose
## ListButton style gives spruce's selection: a dark fill with a colored
## edge). Its cover sits in a rounded frame beside its name and a second
## line, which brightens a step while the row is selected.

const P = preload("../assets/palette.gd")

var _focused := false

func _ready() -> void:
	ThemeManager.theme_settings_updated.connect(_apply_colors)

func _apply_colors() -> void:
	%ArtistName.add_theme_color_override("font_color", P.TEXT if _focused else P.GRAY)
	%AlbumFallbackCover.modulate = P.YELLOW if _focused else P.GRAY

func setup_album_record(record) -> void:
	$AlbumButtonContainer.show()
	%AlbumName.text = record.name
	%ArtistName.text = str(record.album_artist)
	_load_cover(Artwork.album_image_path(record.asset_id))

func _load_cover(path) -> void:
	_apply_colors()
	var cover: TextureRect = %AlbumCover
	var fallback: TextureRect = %AlbumFallbackCover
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
