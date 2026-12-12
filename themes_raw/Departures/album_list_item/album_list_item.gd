extends MarginContainer
## An album's row on a collection page: its cover in a frame beside its name,
## which turns to the board color while the row has focus.

const P = preload("../assets/palette.gd")

var _focused := false

func _ready() -> void:
	ThemeManager.theme_settings_updated.connect(_apply_colors)

func _apply_colors() -> void:
	_tint_name(P.accent_ink() if _focused else P.text())
	var style := $AlbumButtonContainer/Row/Frame.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		style.bg_color = P.frame()
		style.border_color = P.rule()

func setup_album_record(record) -> void:
	$AlbumButtonContainer.show()
	%AlbumName.text = record.name
	%ArtistName.text = str(record.album_artist).to_upper()
	_load_cover(Artwork.album_image_path(record.asset_id))

func _load_cover(path) -> void:
	_apply_colors()
	var cover: TextureRect = %AlbumCover
	var fallback: TextureRect = %AlbumFallbackCover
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
	%AlbumName.add_theme_color_override("font_color", color)
