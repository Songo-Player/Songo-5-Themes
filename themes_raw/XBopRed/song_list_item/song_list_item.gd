extends MarginContainer
var modulate_targets = []
	
func setup_music_record(record):
	if $SongButtonContainer.visible == false: $SongButtonContainer.show()
	if Controller.nav_label.has("Albums"):
		%SongName.text = record.get_title_with_track()
	else:
		%SongName.text = record.title
	%Duration.text = record.get_length_string()
