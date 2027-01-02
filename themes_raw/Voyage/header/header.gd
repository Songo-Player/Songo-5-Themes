extends MarginContainer

var _battery_thread: Thread

var songo_settings = SongoSettings.get_instance()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_show_network_status(DeviceOS.network_connected)
	DeviceOS.network_status_checked.connect(_show_network_status)
	_update_widgets()
	ThemeHelper.song_follow_open_request.connect(_open_song_follow)
	ThemeHelper.song_follow_close_request.connect(_close_song_follow)


func _on_timer_timeout() -> void:
	_update_widgets()
	
func _update_widgets():
	update_time()
	if DeviceOS.battery_info_path != "":
		update_battery_async()
	else:
		%BatteryPercentLabel.text = "N/A*"
		
func update_battery_async() -> void:
	# Still reading from the last refresh, it gets joined in _update_battery_ui.
	if _battery_thread and _battery_thread.is_started(): return
	_battery_thread = Thread.new()
	_battery_thread.start(_thread_get_battery)
	
func _thread_get_battery():
	var capacity = DeviceOS.get_battery_info('capacity')
	var status = DeviceOS.get_battery_info('status')
	call_deferred("_update_battery_ui", capacity, status)
	
func _update_battery_ui(capacity, status) -> void:
	if _battery_thread.is_started(): _battery_thread.wait_to_finish()
	# The battery script prints nothing when the device has no battery.
	if capacity == "":
		%BatteryPercentLabel.text = "N/A*"
		return
	%BatteryPercentLabel.text = str(capacity)
	if int(capacity) >= 90: 
		%BatteryPercentIcon.texture = preload("res://assets/battery-full.svg")
	elif int(capacity) >= 70:
		%BatteryPercentIcon.texture = preload("res://assets/battery-threequarters.svg")
	elif int(capacity) >= 45:
		%BatteryPercentIcon.texture = preload("res://assets/battery-half.svg")
	elif int(capacity) >= 20:
		%BatteryPercentIcon.texture = preload("res://assets/battery-quarter.svg")
	else:
		%BatteryPercentIcon.texture = preload("res://assets/battery.svg")
	
func update_time():
	pass
	#%CurrentOsTimeLabel.text = songo_settings.formatted_time
	
# Songo checks for internet once after boot (see DeviceOS.network_status_checked)
func _show_network_status(connected: bool) -> void:
	%NetworkConnection.visible = connected

func _exit_tree() -> void:
	if _battery_thread and _battery_thread.is_started():
		_battery_thread.wait_to_finish()

func _open_song_follow(music_record: TagLibMusicRecord):
	if music_record == null:
		return
	%SongInfo1.text = music_record.title
	%SongInfo2.text = music_record.album
	%SongInfo3.text = music_record.artist
	%Carousel.refresh()
	
func _close_song_follow():
	print("um?")
	%SongInfo1.text = "No Music Playing"
	%SongInfo2.text = "Silence"
	%SongInfo3.text = "Peace"
	%Carousel.refresh()
