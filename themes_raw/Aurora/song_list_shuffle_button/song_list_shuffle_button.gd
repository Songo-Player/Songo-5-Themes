extends MarginContainer

# Shuffle Button: a list companion for the Song List, the row at the start of
# the list that starts shuffle play. Songo focuses it first when a song list
# opens (it's the companions' first focusable control). Its look is local
# theme overrides on its own nodes.

const P = preload("../assets/palette.gd")

var _page

# Called by Songo once this is ready, with the list page showing it.
func setup_companion(page) -> void:
	_page = page

func _ready() -> void:
	%ShuffleButton.pressed.connect(_on_pressed)
	%ShuffleButton.mouse_entered.connect(%ShuffleButton.grab_focus)
	%ShuffleButton.focus_entered.connect(_tint.bind("font_focus_color"))
	%ShuffleButton.focus_exited.connect(_tint.bind("font_color"))
	_apply_settings()
	ThemeManager.theme_settings_updated.connect(_apply_settings)

func _on_pressed() -> void:
	if _page:
		_page.kick_off_shuffle()

# The icon and text follow the button's font color, as list rows do.
func _tint(color_name: String) -> void:
	var color: Color = %ShuffleButton.get_theme_color(color_name)
	for node in [%ShuffleIcon, %ShuffleText1, %ShuffleText2]:
		node.modulate = color

# Follows the Accent Colour setting, as background_root does for the app's
# own buttons.
func _apply_settings() -> void:
	var accent := P.accent()
	for style_name in ["focus", "pressed"]:
		var style := %ShuffleButton.get_theme_stylebox(style_name) as StyleBoxFlat
		if style: style.bg_color = accent
	_retint()

func _retint() -> void:
	_tint("font_focus_color" if %ShuffleButton.has_focus() else "font_color")
