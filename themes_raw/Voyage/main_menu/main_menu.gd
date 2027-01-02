@tool
extends MarginContainer

var songo_settings = SongoSettings.get_instance()

@onready var small_item_scn = load("res://theme_dev/themes_raw/Voyage/main_menu/menu_item_sm.tscn")
@onready var large_item_scn = load("res://theme_dev/themes_raw/Voyage/main_menu/menu_item_lg.tscn")
@onready var path = $Path2D
@onready var path_follow = %PathFollow2D

var dot_move_time: float = 0.2
var _dot_tween: Tween
var _dot_target: float = -1.0

var buttons = []
# RYE-TODO: break out editor preview menu items into some kind of helper
const EDITOR_PREVIEW_ITEMS := [
	["All Songs", "res://assets/music.svg"],
	["Albums", "res://assets/record.svg"],
	["Artists", "res://assets/user.svg"],
	["Playlists", "res://assets/layergroup.svg"],
	["Settings", "res://assets/gear.svg"],
	["Exit", "res://assets/exit_walk.svg"],
]

const BUTTON_COLORS = {
	"All Songs": [Color("#EB7d54"),Color("#18100C")],
	"Albums": [Color("#F6BE67"),Color("#18100C")],
	"Artists": [Color("#F6EFD5"),Color("#18100C")],
	"Playlists": [Color("#A5937D"),Color("#18100C")],
	"Settings": [Color("#18100C"),Color("#F6EFD5")],
	"Exit": [Color("#F05462"),Color("#18100C")]
}

func _ready():
	set_process(false)
	setup_day_time_widget()
	_set_current_time()

	var menu_items := _resolve_menu_items()
	var total := menu_items.size()
	var primary_count := total - 2
	for i in range(total):
		var menu_item = menu_items[i]
		if i < primary_count:
			var lg_item = large_item_scn.instantiate()
			%MainMenuItems.add_child(lg_item)
			var lg_item_colors = BUTTON_COLORS[menu_item.label]
			lg_item.setup(lg_item_colors[0], menu_item.label, lg_item_colors[1], menu_item.action)
			buttons.append(lg_item)
			#curve.add_point(path.to_local(lg_item.path_coord.global_position))
			print(lg_item.path_coord.global_position)
			continue

		var item = small_item_scn.instantiate()
		%SubMenuItems.add_child(item)
		var item_colors = BUTTON_COLORS[menu_item.label]
		item.setup(item_colors[0], menu_item.icon(), item_colors[1], menu_item.action)
		buttons.append(item)
	await get_tree().process_frame
	var curve = Curve2D.new()
	for button in buttons:	
		curve.add_point(path.to_local(button.path_coord.global_position))
	
	var count = curve.point_count
	if count >= 3:
		var before := curve.get_point_position(count - 3)  # 4th from last after the insert
		var after := curve.get_point_position(count - 2)   # 2nd from last after the insert
		curve.add_point(Vector2(after.x, before.y), Vector2.ZERO, Vector2.ZERO, count - 2)
	
	path.curve = curve
	path_follow.progress = 0.0
	path_follow.loop = false  # stops the dot wrapping to the start at the last point
	
	for button in buttons:
		for child in button.get_children():
			if child is BaseButton:
				child.focus_entered.connect(_move_dot_to.bind(button))
				child.pressed.connect(_move_dot_to.bind(button))
				break
				
func _set_current_time():
	%CurrentTime.text = songo_settings.formatted_time

	
	
func setup_day_time_widget():
	const DAYS := ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
	var day_name: String = DAYS[Time.get_datetime_dict_from_system()["weekday"]]
	%DayOfWeek.text = day_name.to_upper()
	
	var date: Dictionary = Time.get_date_dict_from_system()
	var formatted: String = "%02d/%02d/%02d" % [date.month, date.day, date.year % 100]
	%Date.text = formatted
	
func _resolve_menu_items() -> Array[MenuItemData]:
	if Engine.is_editor_hint():
		var preview: Array[MenuItemData] = []
		for entry in EDITOR_PREVIEW_ITEMS:
			preview.append(MenuItemData.new(entry[0], entry[1], Callable()))
		return preview
	return Controller.menu_items
	
func _move_dot_to(button) -> void:
	# How far along the path this button's point is, in pixels.
	var coord: Vector2 = path.to_local(button.path_coord.global_position)
	var target: float = path.curve.get_closest_offset(coord)

	# A click fires both focus_entered and pressed, so ignore the repeat.
	if is_equal_approx(target, _dot_target):
		return
	_dot_target = target

	if _dot_tween:
		_dot_tween.kill()
	_dot_tween = create_tween()
	_dot_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_dot_tween.tween_property(path_follow, "progress", target, dot_move_time)
