extends MarginContainer
## An album's row on a collection page, written on a ruled notebook line
## (the line and the highlighter mark on focus come from the theme's
## ListButton styles), with a tiny polaroid of its art, tilted its own way.

const P = preload("../assets/palette.gd")
const Squiggle = preload("../assets/squiggle.gd")

func _ready() -> void:
	for label in find_children("*", "Label", true, false):
		label.material = Squiggle.material(0.15)

func setup_album_record(record) -> void:
	$AlbumButtonContainer.show()
	%AlbumName.text = record.name
	%ArtistName.text = "by %s" % record.album_artist
	# Each record's polaroid leans its own way, the same way every time.
	%AlbumPhoto.tilt_degrees = float(hash(str(record.name)) % 9 - 4)
	%AlbumPhoto.show_record("album", record)

func _on_button_focus_entered() -> void:
	%AlbumName.add_theme_color_override("font_color", P.PENCIL_DARK)

func _on_button_focus_exited() -> void:
	%AlbumName.add_theme_color_override("font_color", P.PENCIL)
