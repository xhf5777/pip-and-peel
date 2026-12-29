extends "res://paper.gd"

const Logic=preload("res://table.gd")
const Ink=preload("res://ink.gd")
const Stock=preload("res://stock.gd")
const MAP={KEY_SPACE:"go",KEY_ENTER:"go",KEY_KP_ENTER:"go",KEY_H:"help",KEY_ESCAPE:"back",KEY_D:"stock",KEY_U:"undo",KEY_E:"end",KEY_R:"reset",KEY_LEFT:"left",KEY_RIGHT:"right",KEY_UP:"left",KEY_DOWN:"right",KEY_N:"next",KEY_TAB:"tab",KEY_BACKSPACE:"back",KEY_M:"motion",KEY_MINUS:"minus",KEY_EQUAL:"plus",KEY_PLUS:"plus"}
var t=Logic.new()
var ui=Ink.new()
var dialog:="home"
var selected:=-1
var warning:=""
var new_number:=Stock.REF

func key_from(event:InputEventKey)->String:
	if event.echo or not event.pressed or event.alt_pressed or event.meta_pressed or event.ctrl_pressed:return ""
	if event.keycode>=KEY_1 and event.keycode<=KEY_8:return str(event.keycode-KEY_1+1)
	if event.keycode>=KEY_KP_1 and event.keycode<=KEY_KP_8:return str(event.keycode-KEY_KP_1+1)
	if event.keycode==KEY_TAB and event.shift_pressed:return "untab"
	return MAP.get(event.keycode,"")

func control(key:String):
	if key=="" or fields.is_empty():return
	var action=key
	if action in ["tab","untab"]:
		tab(action)
		return
	if action=="go" and focus_index in range(fields.size()):action=fields[focus_index][1]
	focus_index=-1
	hover=""
	stop_mark()
	if action=="motion":
		quiet=not quiet
		refresh()
		return
	var before=t.mode
	if dialog!="":overlay(action)
	elif action=="reset":dialog="reset"
	elif action=="help":dialog="help"
	elif action=="stock":dialog="stock"
	elif t.mode in ["lost","won"]:
		if action=="go":
			t.start(t.number)
			changed()
		elif action=="next":
			new_number=(t.number%9999)+1
			dialog="home"
	elif action in ["left","right"]:
		var count={"play":4,"pick":3,"swap":8}[t.mode]
		var slot=selected
		if slot<0:slot=-1 if action=="right" else 0
		for i in count:
			slot=posmod(slot+(1 if action=="right" else -1),count)
			if t.mode!="play" or t.which(slot)>=0:
				select(slot)
				break
	elif action.is_valid_int():
		var slot=int(action)-1
		if slot in range({"play":4,"pick":3,"swap":8}[t.mode]):select(slot)
	elif action=="back":
		if t.mode=="swap":t.back()
		changed()
	elif action=="go":
		if selected<0:warning="Choose a block first."
		elif t.mode=="play":
			if t.press(selected):
				changed()
				stamp()
			else:warning="Not enough ink for this block."
		elif t.mode=="pick" and t.choose(selected):changed()
		elif t.mode=="swap" and t.trade(selected):changed()
	elif t.mode=="play":
		if action=="undo":
			if t.restore():changed()
			else:warning="Nothing to undo on this shift."
		elif action=="end":
			if t.can_act():dialog="early"
			else:
				t.end()
				changed()
	if before!=t.mode:changed()
	refresh()

func select(slot:int):
	if t.mode=="play" and t.which(slot)<0:
		warning="That slot is empty."
		selected=-1
		return
	selected=slot
	warning=""

func overlay(action:String):
	if dialog=="home":
		if action in ["minus","left"]:new_number=posmod(new_number-2,9999)+1
		elif action in ["plus","right","next"]:new_number=new_number%9999+1
		elif action=="help":dialog="how"
		elif action=="go":
			t.start(new_number)
			dialog=""
			changed()
	elif dialog in ["help","how","stock"]:
		if action in ["back","go","close"] or (action=="help" and dialog!="stock") or (action=="stock" and dialog=="stock"):
			dialog="home" if dialog=="how" else ""
	elif action in ["back","close"]:dialog=""
	elif action=="go":
		if dialog=="reset":
			new_number=t.number
			dialog="home"
		else:
			t.end()
			dialog=""
		changed()

func changed():
	selected=-1
	warning=""

func refresh():
	fields=ui.build(self)
	queue_redraw()

func _draw():
	ui.paint(self)
