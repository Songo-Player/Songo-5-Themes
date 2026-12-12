extends MarginContainer
## An album's row on a collection page: its cover as a little print,
## developed in black and white, beside its name. The row under focus shows
## the print in color and brightens the name.

const P = preload("../assets/palette.gd")
const SILVER = preload("../assets/silver_print.tres")

var _focused := false

func _ready() -> void:
	%AlbumCover.material = SILVER
	ThemeManager.theme_settings_updated.connect(_apply_focus)

func setup_album_record(record) -> void:
	$AlbumButtonContainer.show()
	%AlbumName.text = record.name
	%ArtistName.text = str(record.album_artist).to_upper()
	_load_cover(Artwork.album_image_path(record.asset_id))

func _load_cover(path) -> void:
	_apply_focus()
	var cover: TextureRect = %AlbumCover
	var fallback: TextureRect = %AlbumFallbackCover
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
	%AlbumName.add_theme_color_override("font_color", P.TEXT_BRIGHT if _focused else P.TEXT)
	# Under the spotlight, the print comes up in color.
	%AlbumCover.material = null if _focused else SILVER
