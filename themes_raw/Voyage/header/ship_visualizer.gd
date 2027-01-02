extends Control

@export var container: Control ## Node that acts as the visual container; travel is half its height each way
@export var edge_padding := 0.0 ## Pixels to stop short of the container's top and bottom edges
@export var fallback_offset := 50.0 ## Vertical travel distance used only if no container is set
@export_range(0.0, 500.0, 1.0, "or_greater") var max_x_offset := 50.0 ## Furthest the control moves right of its starting x, in pixels
@export var split_hz := 632.0 ## Below this is "low", above is "high"
@export var sensitivity := 2.0 ## Vertical only. Higher = reaches the edges more easily
@export var high_boost_db := 12.0 ## Music is naturally bass-heavy; this evens it out. 0 = raw comparison
@export var vertical_smooth_speed := 10.0 ## Higher = snappier, lower = floatier
@export var horizontal_smooth_speed := 10.0 ## Higher = snappier, lower = floatier
@export var invert := false ## If true, highs move down and lows move up

const MIN_HZ := 20.0
const MAX_HZ := 20000.0
const BANDS_PER_SIDE := 8

# The engine's spectrum (see SongoPlayer.get_spectrum)
var spectrum

# Resting x position; the horizontal offset is added to this
var base_x := 0.0


func _ready() -> void:
	spectrum = SongoPlayer.get_spectrum()
	base_x = position.x


func _process(delta: float) -> void:
	if not spectrum or DeviceOS.sleeping: return

	var target_x := base_x
	var target_y := 0.0
	if SongoPlayer.is_playing():
		var low := _get_energy(MIN_HZ, split_hz, 0.0)
		var high := _get_energy(split_hz, MAX_HZ, high_boost_db)

		# -1 = all low, 0 = equal, 1 = all high
		var balance := clampf((high - low) * sensitivity, -1.0, 1.0)

		# Negative y is up in Godot, so highs move the control up
		target_y = -balance * _get_max_offset()
		if invert: target_y = -target_y

		# 0 = silence, 1 = both ranges at full loudness, so this only ever pushes right
		var combined := (low + high) / 2.0
		target_x += combined * maxf(max_x_offset, 0.0)

	position.x = _smooth(position.x, target_x, horizontal_smooth_speed, delta)
	position.y = _smooth(position.y, target_y, vertical_smooth_speed, delta)


# Smoothing that behaves the same at any frame rate
func _smooth(from: float, to: float, speed: float, delta: float) -> float:
	return lerpf(from, to, 1.0 - exp(-speed * delta))


# Read every frame, so it stays correct if the container is resized
func _get_max_offset() -> float:
	if not is_instance_valid(container): return fallback_offset
	return maxf(container.size.y / 2.0 - edge_padding, 0.0)


# Average loudness (0 to 1) of a frequency range, sampled in logarithmic bands
func _get_energy(from_hz: float, to_hz: float, boost_db: float) -> float:
	var total := 0.0
	for i in range(BANDS_PER_SIDE):
		var start_hz := from_hz * pow(to_hz / from_hz, float(i) / BANDS_PER_SIDE)
		var end_hz := from_hz * pow(to_hz / from_hz, float(i + 1) / BANDS_PER_SIDE)
		var magnitude: float = spectrum.get_magnitude_for_frequency_range(start_hz, end_hz).length()
		total += clampf((linear_to_db(magnitude) + boost_db + 60.0) / 60.0, 0.0, 1.0)
	return total / BANDS_PER_SIDE
