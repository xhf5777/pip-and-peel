extends "res://paper.gd"

const Stock=preload("res://stock.gd")
const Ink=preload("res://ink.gd")
var id=Stock.REF
var chosen=-1
var proof=Ink.new()

func key_from(event:InputEventKey)->String:
	if event.echo or not event.pressed or event.alt_pressed or event.meta_pressed or event.ctrl_pressed:return ""
	if event.keycode>=KEY_1 and event.keycode<=KEY_4:return str(event.keycode-KEY_1+1)
	if event.keycode==KEY_TAB:return "untab" if event.shift_pressed else "tab"
	return {KEY_LEFT:"minus",KEY_RIGHT:"plus",KEY_ENTER:"go",KEY_SPACE:"go"}.get(event.keycode,"")

func control(key:String):
	if key in ["tab","untab"]:
		tab(key)
		return
	var action=key
	if key=="go" and focus_index in range(fields.size()):action=fields[focus_index][1]
	focus_index=-1
	if action in ["minus","plus"]:
		id=posmod(id-1+(-1 if action=="minus" else 1),9999)+1
		chosen=-1
	elif action.is_valid_int() and int(action) in range(1,5):
		chosen=int(action)-1
	refresh()

func refresh():
	fields=proof.first_impression(self)
	queue_redraw()

func _draw():
	proof.paint(self)
