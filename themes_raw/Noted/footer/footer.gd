extends MarginContainer
## Bottom of the page: where you are, written on a strip of masking tape,
## and the app version jotted small in pencil.

const Squiggle = preload("../assets/squiggle.gd")

# Tape past each end of the writing.
const TAPE_PADDING := 14.0

# Song follow: Songo's now playing bar, shown above the footer while music
# plays and the song view isn't open. ThemeHelper says when to show it, and
# its sides follow Songo's content margin so it lines up with the page.
const SONG_FOLLOW_SCENE = preload("../song_follow/song_follow.tscn")
var _song_follow: Control

func _ready() -> void:
	_setup_song_follow()
	%VersionLabel.text = "v" + str(SongoDataResource.VERSION).trim_prefix("v").trim_prefix("V")
	%RouteLabel.material = Squiggle.material(0.15)
	%VersionLabel.material = Squiggle.material(0.15)
	_update_route()
	Controller.page_changed.connect(_update_route)

func _update_route() -> void:
	%RouteLabel.text = " > ".join(Controller.nav_label).to_lower()
	_fit_tape.call_deferred()

# The tape is torn to fit what's written on it.
func _fit_tape() -> void:
	var label: Label = %RouteLabel
	var font := label.get_theme_font("font")
	var width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
	%Tape.length = minf(width, label.size.x) + TAPE_PADDING * 2.0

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
