extends MarginContainer
## spruce's tips bar: yellow button glyphs with what they do on this page,
## and the app version tucked in on the right.

const P = preload("../assets/palette.gd")
const Hints = preload("../assets/button_hints.gd")

const MAIN_MENU_HINTS := [["A", "Open"]]
const LIST_HINTS := [["A", "Select"], ["B", "Back"]]

var _hints: Control

# Song follow: Songo's now playing bar, shown above the footer while music
# plays and the song view isn't open. ThemeHelper says when to show it, and
# its sides follow Songo's content margin so it lines up with the page.
const SONG_FOLLOW_SCENE = preload("../song_follow/song_follow.tscn")
var _song_follow: Control

func _ready() -> void:
	_setup_song_follow()
	%VersionLabel.text = "Songo " + str(SongoDataResource.VERSION)
	Controller.page_changed.connect(_update_hints)
	SongoPlayer.updated_repeat.connect(_update_hints)
	_update_hints()

# On the now playing page X turns repeat on and off. Turning it off goes
# back to the order the queue was playing in, so the hint names what X
# switches to.
func _song_hints() -> Array:
	var x_action := "Repeat"
	if SongoPlayer.repeating:
		x_action = "Shuffle" if SongoPlayer.play_mode == SongoPlayer.MODE.SHUFFLE else "Linear"
	return [["B", "Back"], ["X", x_action], ["SELECT", "Info"]]

func _update_hints() -> void:
	var pairs: Array = LIST_HINTS
	if Controller.is_song_view(Controller.active_container):
		pairs = _song_hints()
	elif Controller.nav_label.size() <= 1:
		pairs = MAIN_MENU_HINTS
	if _hints: _hints.queue_free()
	_hints = Hints.build(pairs)
	%Row.add_child(_hints)
	%Row.move_child(_hints, 0)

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
