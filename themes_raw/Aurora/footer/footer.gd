extends MarginContainer
## Aurora's footer: the page's button hints in a navy pill at the left, and
## Back in a pill of its own at the right (not on the main menu). The hints
## are all in the scene; this shows the ones for the page that's open.

# Song follow: Songo's now playing bar, shown above the footer while music
# plays and the song view isn't open. ThemeHelper says when to show it, and
# its sides follow Songo's content margin so it lines up with the page.
const SONG_FOLLOW_SCENE = preload("../song_follow/song_follow.tscn")
var _song_follow: Control

func _ready() -> void:
	_setup_song_follow()
	# The main menu fits its buttons under it
	%SongFollowSlot.add_to_group(&"aurora_song_follow")
	Controller.page_changed.connect(_update_hints)
	SongoPlayer.updated_repeat.connect(_update_hints)
	_update_hints()

func _update_hints() -> void:
	var song_view: bool = Controller.is_song_view(Controller.active_container)
	var main_menu: bool = Controller.nav_label.size() <= 1 and not song_view
	%SelectHint.visible = not song_view
	%PauseHint.visible = song_view
	%RepeatHint.visible = song_view
	%InfoHint.visible = song_view
	%BackPill.visible = not main_menu
	# On Now Playing, X turns repeat on and off: the hint names what X
	# switches to.
	var x_action := "Repeat"
	if SongoPlayer.repeating:
		x_action = "Shuffle" if SongoPlayer.play_mode == SongoPlayer.MODE.SHUFFLE else "Linear"
	%RepeatHint.action = x_action

func _setup_song_follow() -> void:
	ThemeHelper.song_follow_open_request.connect(_open_song_follow)
	ThemeHelper.song_follow_close_request.connect(_close_song_follow)
	ThemeHelper.content_margin_changed.connect(_apply_song_follow_margin)
	_apply_song_follow_margin(ThemeHelper.content_margin)

func _open_song_follow(music_record: TagLibMusicRecord) -> void:
	if _song_follow == null:
		_song_follow = SONG_FOLLOW_SCENE.instantiate()
		%SongFollowSlot.add_child(_song_follow)
	%SongFollowSlot.show()
	if music_record != null && _song_follow.has_method("setup_display_for"):
		_song_follow.setup_display_for(music_record)

func _close_song_follow() -> void:
	%SongFollowSlot.hide()
	if _song_follow != null:
		_song_follow.queue_free()
		_song_follow = null

func _apply_song_follow_margin(margin: int) -> void:
	%SongFollowSlot.add_theme_constant_override("margin_left", margin)
	%SongFollowSlot.add_theme_constant_override("margin_right", margin)
