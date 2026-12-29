extends Node2D

# A press stays on one sheet. Small windows recompose the job rather than
# shrinking the desktop sheet. Let Godot scale type and transform input together.
var layout := "desk"
var sheet := Vector2i(1280, 800)
var finger := -1
var held := ""
var active := ""
var hover := ""
var focus_index := -1
var fields := []
var quiet := false
var mark_time := 0.0

func _ready():
	set_process(false)
	var window := get_window()
	window.size_changed.connect(reflow)
	reflow()

func reflow():
	var window := get_window()
	var size := window.size
	if DisplayServer.get_name() == "headless":
		size = Vector2i(1280, 800)
	arrange(size)
	if window.content_scale_size != sheet:
		window.content_scale_size = sheet

func arrange(size: Vector2i):
	if size.x <= 0 or size.y <= 0:
		return
	var ratio := float(size.x) / size.y
	if size.x >= 1000 and size.y >= 600 and ratio >= 1.24:
		layout = "desk"
		sheet = Vector2i(1280, 800)
	elif ratio > 1.18:
		layout = "wide"
		sheet = Vector2i(clampi(roundi(390.0 * ratio), 760, 900), 390)
	else:
		layout = "tall"
		sheet = Vector2i(390, clampi(roundi(390.0 / ratio), 720, 900))
	cancel_gesture()
	focus_index = -1
	stop_mark()
	refresh()

func at(point: Vector2) -> String:
	for area in fields:
		if area[0].has_point(point):
			return area[1]
	return ""

func cancel_gesture():
	finger = -1
	held = ""
	active = ""
	hover = ""

func lift(id: int, point: Vector2, cancelled: bool):
	if id != finger:
		return
	var action := held
	var commit := not cancelled and action != "" and action == at(point)
	cancel_gesture()
	if commit:
		control(action)
	else:
		refresh()

func lower(id: int, point: Vector2):
	if finger != -1:
		return
	finger = id
	focus_index = -1
	hover = ""
	held = at(point)
	active = held
	refresh()

func drag(id: int, point: Vector2):
	if finger != id:
		return
	# Leaving a block disarms it until the next press.
	if held != "" and at(point) != held:
		active = ""
		held = ""
		refresh()

func _input(event):
	if event is InputEventKey:
		var act: String = key_from(event)
		if act == "":
			return
		cancel_gesture()
		control(act)
	elif event is InputEventMouseMotion:
		if finger == -2:
			drag(-2, event.position)
		elif finger == -1:
			var k := at(event.position)
			if hover != k:
				hover = k
				refresh()
		return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and not event.canceled:
			lower(-2, event.position)
		else:
			lift(-2, event.position, event.canceled)
	elif event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			lower(event.index, event.position)
		else:
			lift(event.index, event.position, event.canceled)
	elif event is InputEventScreenDrag:
		drag(event.index, event.position)
	else:
		return
	get_viewport().set_input_as_handled()

func _notification(what: int):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree():
		cancel_gesture()
		focus_index = -1
		stop_mark()
		refresh()

func tab(key: String):
	var reverse := key == "untab"
	if focus_index < 0:
		focus_index = fields.size() - 1 if reverse else 0
	else:
		focus_index = posmod(focus_index + (-1 if reverse else 1), fields.size())
	refresh()

# The counter changes immediately. Only the ink settling on paper is animated.
func stamp():
	if quiet:
		return
	mark_time = 0.18
	set_process(true)

func stop_mark():
	mark_time = 0.0
	set_process(false)

func _process(delta):
	mark_time = maxf(0.0, mark_time - delta)
	if mark_time == 0.0:
		set_process(false)
	refresh()

func refresh(): pass
func control(_action: String): pass
func key_from(_event: InputEventKey) -> String: return ""

