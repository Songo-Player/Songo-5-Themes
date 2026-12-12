extends MarginContainer
## A playlist's row on a collection page, written on a ruled notebook line
## (the line and the highlighter mark on focus come from the theme's
## ListButton styles), with a tiny polaroid of its art, tilted its own way.

const P = preload("../assets/palette.gd")
const Squiggle = preload("../assets/squiggle.gd")

func _ready() -> void:
	for label in find_children("*", "Label", true, false):
		label.material = Squiggle.material(0.15)

func setup_playlist_record(record) -> void:
	$PlaylistButtonContainer.show()
	%PlaylistName.text = record.name
	%PlaylistSummary.text = get_song_summary(record.music_records)
	# Each record's polaroid leans its own way, the same way every time.
	%PlaylistPhoto.tilt_degrees = float(hash(str(record.name)) % 9 - 4)
	%PlaylistPhoto.show_record("playlist", record)

func _on_button_focus_entered() -> void:
	%PlaylistName.add_theme_color_override("font_color", P.PENCIL_DARK)

func _on_button_focus_exited() -> void:
	%PlaylistName.add_theme_color_override("font_color", P.PENCIL)

func get_song_summary(songs: Array) -> String:
	if songs.is_empty():
		return "nothing here yet"
	var total_seconds := 0.0
	for song in songs:
		total_seconds += song.raw_length
	var hours := int(total_seconds / 3600)
	var minutes := int((int(total_seconds) % 3600) / 60)
	var duration := "%dh %dm" % [hours, minutes] if hours > 0 else "%d min" % minutes
	return "%d song%s, %s" % [songs.size(), "" if songs.size() == 1 else "s", duration]
