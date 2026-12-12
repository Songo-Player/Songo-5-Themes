extends MarginContainer
## Bottom edge: a strip of film with the scene number (how deep you are),
## the way you came, and the app version as the reel. The film winds on a
## few frames whenever the page changes.

const P = preload("../assets/palette.gd")

var _wind: Tween

# Song follow: Songo's now playing bar, shown above the footer while music
# plays and the song view isn't open. ThemeHelper says when to show it, and
# its sides follow Songo's content margin so it lines up with the page.
const SONG_FOLLOW_SCENE = preload("../song_follow/song_follow.tscn")
var _song_follow: Control

func _ready() -> void:
	_setup_song_follow()
	%VersionLabel.text = "REEL " + str(SongoDataResource.VERSION).to_upper().trim_prefix("V")
	_update_route(false)
	Controller.page_changed.connect(_update_route)
	_apply_settings()
	ThemeManager.theme_settings_updated.connect(_apply_settings)

func _apply_settings() -> void:
	%SceneLabel.add_theme_color_override("font_color", P.accent_ink())

func _update_route(wind := true) -> void:
	var route: Array = Controller.nav_label
	%SceneLabel.text = "SC. %d" % maxi(route.size(), 1)
	%RouteLabel.text = " / ".join(route).to_upper()
	if not wind: return
	if _wind: _wind.kill()
	_wind = create_tween()
	_wind.tween_property(%Strip, "offset", %Strip.offset + 36.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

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
