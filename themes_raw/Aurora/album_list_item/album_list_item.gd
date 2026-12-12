extends MarginContainer
## An album's row in a list, drawn over the host's own button, whose
## ListButton style is Aurora's: a full pill, filled with the accent when it
## has focus. Its cover sits in a rounded frame beside its name, over a second
## line in grey. When the row has focus its cover grows a little and turns
## round, and the grey line brightens a step.

const P = preload("../assets/palette.gd")

const FRAME_RADIUS := 8
const FOCUS_SCALE := 1.2

var _focused := false
var _frame_style: StyleBoxFlat
@onready var _frame := $AlbumButtonContainer/Row/Frame as PanelContainer
# The cover, drawn by card_face.gd so it can be rounded.
@onready var _cover: Control = %AlbumCover

func _ready() -> void:
	ThemeManager.theme_settings_updated.connect(_apply_colors)
	# Every row's frame starts from the same style; this one gets its own
	# copy, as its corners change with focus.
	_frame_style = (_frame.get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
	_frame.add_theme_stylebox_override("panel", _frame_style)

# Focused: a little bigger (scaled about its centre, so the row keeps its
# height and the cover stays centred in it) and round. Otherwise its
# rounded square.
func _show_frame_focus() -> void:
	_frame.pivot_offset = _frame.size / 2.0
	_frame.scale = Vector2.ONE * (FOCUS_SCALE if _focused else 1.0)
	_set_frame_radius(ceilf(_frame.size.x / 2.0) if _focused else float(FRAME_RADIUS))

func _set_frame_radius(radius: float) -> void:
	_frame_style.set_corner_radius_all(int(radius))
	_cover.radius = radius

func _apply_colors() -> void:
	%ArtistName.add_theme_color_override("font_color", P.TEXT if _focused else P.TEXT_DIM)
	%AlbumFallbackCover.modulate = P.TEXT if _focused else P.TEXT_DIM

func setup_album_record(record) -> void:
	$AlbumButtonContainer.show()
	%AlbumName.text = record.name
	%ArtistName.text = str(record.album_artist)
	_load_cover(Artwork.album_image_path(record.asset_id))

# The cover is a card_face.gd, which draws its picture with rounded corners.
func _load_cover(path) -> void:
	_apply_colors()
	var cover := _cover
	var fallback: TextureRect = %AlbumFallbackCover
	fallback.get_parent().show()
	cover.hide()
	if not path: return
	var loader = AsyncImageLoader.load_async(path)
	loader.image_loaded.connect(func(texture):
		if not is_instance_valid(cover): return
		cover.picture = texture
		cover.show()
		fallback.get_parent().hide()
	)

func _on_button_focus_entered() -> void:
	_focused = true
	_apply_colors()
	_show_frame_focus()

func _on_button_focus_exited() -> void:
	_focused = false
	_apply_colors()
	_show_frame_focus()
