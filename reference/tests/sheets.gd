extends SceneTree
# Recompose the real screen, measure its text and operate its controls.
# No snapshots are injected into the table. Every route begins at the cover.
const Shop=preload("res://shop.tscn")
const Stock=preload("res://stock.gd")
const SIZES=[
	Vector2i(1440,900),Vector2i(390,844),Vector2i(844,390),
	Vector2i(390,720),Vector2i(390,900),Vector2i(760,390),Vector2i(900,390)]
var s
var visited:=0
var actions:=0
var labels:=0
var taps:=0
var checks:=0
var errors:=0
var shown:={}
var widths:={}
var cards:={}
var phrases:={}
var completed:=0
var hint:=""

func _initialize():
	play.call_deferred()

func test(success,why):
	checks+=1
	if success:return
	errors+=1
	if shown.has(why):return
	shown[why]=true
	if shown.size()<25:print("FAILED ",hint," ",why)

func audit():
	visited+=1
	hint=str(s.sheet)+" "+s.dialog+" "+s.t.mode
	var limits=Rect2(Vector2.ZERO,Vector2(s.sheet))
	var font=ThemeDB.fallback_font
	var fields=s.fields
	var bounds=[]
	var words=[]
	for cmd in s.ui.ops:
		if cmd[0]!="t" or cmd[2]=="":continue
		var msg=cmd[2]
		var key=str(cmd[3])+"|"+msg
		var pt=cmd[3]
		if not widths.has(key):
			widths[key]=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
		var w=widths[key]
		var span=cmd[5] if cmd[5]>0 else cmd[6]
		var x=cmd[1][0]+(round((span-w)*.5) if cmd[5]>0 else 0.0)
		var bottom=cmd[1][1]
		# Approximate visible Latin ink box at the real advance and baseline.
		# The pixel evidence is separate and includes all artwork.
		var box=Rect2(x,bottom-pt*.77,w,pt*.95)
		test(span==0 or w<=span,"width %s %s/%s"%[msg,w,span])
		test(limits.encloses(box),"off sheet "+msg)
		for j in bounds.size():
			if box.intersects(bounds[j]):
				test(false,"overlap "+words[j]+" / "+msg)
		bounds.append(box)
		words.append(msg)
		phrases[key]=true
		labels+=1
	for i in fields.size():
		var field=fields[i]
		var rect=field[0]
		test(limits.encloses(rect) and minf(rect.size.x,rect.size.y)>=48,"target extent "+field[1])
		test(s.at(rect.get_center())==field[1],"target center "+field[1])
		for j in i:test(not fields[j][0].intersects(rect),"hitbox overlap")
		actions+=1

func position(action):
	for field in s.fields:
		if field[1]==action:return field[0].get_center()
	test(false,"missing target "+action)
	return Vector2(-3,-3)

func touch(point,down,index=1,abort=false):
	var event=InputEventScreenTouch.new()
	event.index=index
	event.position=point
	event.pressed=down
	event.canceled=abort
	s._input(event)

func drag(point):
	var event=InputEventScreenDrag.new()
	event.index=1
	event.position=point
	s._input(event)

func choose(action):
	var point=position(action)
	touch(point,true)
	test(s.held==action,"pressed "+action)
	touch(point,false)
	test(s.held=="" and s.finger==-1,"released "+action)
	taps+=1
	audit()

func keyboard(code,reverse=false,echo=false):
	var k=InputEventKey.new()
	k.keycode=code as Key
	k.pressed=true
	k.shift_pressed=reverse
	k.echo=echo
	s._input(k)
	k.pressed=false
	s._input(k)
	audit()

func fresh(size):
	if s:
		root.remove_child(s)
		s.free()
	s=Shop.instantiate()
	root.add_child(s)
	s.arrange(size)
	test(s.dialog=="home" and s.new_number==412,"fresh cover")
	audit()

func exercise(size):
	fresh(size)
	var t=s.t
	var center=position("go")
	touch(center,true)
	touch(center,false,1,true)
	test(s.dialog=="home" and s.finger==-1,"cancelled touch")
	touch(center,true)
	drag(Vector2(-4,3))
	drag(center)
	touch(center,false)
	test(s.dialog=="home","leave and return")
	touch(center,true)
	touch(position("plus"),true,2)
	touch(position("plus"),false,2)
	test(s.held=="go" and s.finger==1 and s.new_number==412,"second finger ignored")
	s._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	touch(center,false)
	test(s.dialog=="home" and s.finger==-1 and s.active=="","focus loss")
	touch(center,true)
	s.arrange(Vector2i(size.y,size.x))
	touch(center,false)
	test(s.dialog=="home" and s.finger==-1,"resize while held")
	s.arrange(size)
	keyboard(KEY_TAB,true)
	test(s.focus_index==s.fields.size()-1,"reverse Tab")
	keyboard(KEY_TAB)
	test(s.focus_index==0,"wrap Tab")
	choose("help")
	choose("motion")
	test(s.quiet and s.dialog=="how","reduced motion")
	choose("close")
	keyboard(KEY_ENTER,false,true)
	test(s.dialog=="home","held key")
	choose("go")
	var original=t.compact()
	choose("end")
	test(s.dialog=="early","premature end")
	choose("close")
	choose("3")
	touch(position("go"),true)
	s.arrange(Vector2i(844,390) if size.x<size.y else Vector2i(390,844))
	touch(position("go"),false)
	test(s.selected==2 and original==t.compact(),"rotate with a selected block")
	audit()
	s.arrange(size)
	choose("go")
	test(s.mark_time==0 and not s.is_processing() and t.total==7,"silent impression")
	choose("4")
	choose("stock")
	keyboard(KEY_E)
	keyboard(KEY_1)
	choose("close")
	test(s.selected==3 and t.total==7 and t.turn==1,"drawer guard")
	choose("help")
	choose("motion")
	choose("close")
	choose("go")
	test(t.total==12 and t.ink==0 and s.mark_time>0 and s.is_processing(),"animated impression")
	s._process(.21)
	test(s.mark_time==0 and not s.is_processing(),"animation stops")
	var dry=t.compact()
	choose("1")
	keyboard(KEY_ENTER)
	test(t.compact()==dry and s.warning!="","no credit")
	choose("undo")
	test(t.total==7 and t.ink==1,"undo")
	choose("reset")
	choose("go")
	choose("go")
	test(t.compact()==original,"clean restart")
	for turn in 4:
		choose("end")
		choose("go")
	test(t.mode=="lost" and t.target()-t.total==34,"four empty shifts")
	choose("next")
	test(s.dialog=="home" and s.new_number==413,"next book")

func replay(size,trial):
	fresh(size)
	choose("go")
	var t=s.t
	for job in 3:
		for item in trial[2][job]:
			var row=item.map(func(z):return int(z))
			if t.turn<row[0]:
				choose("end")
				if s.dialog=="early":choose("go")
			var before=t.compact()
			choose(str(row[1]+1))
			test(t.compact()==before and s.selected==row[1],"preview only")
			choose("go")
			if t.record.is_empty():
				test(false,"no print")
				return
			test(t.record.back()==row,"expected ink, points, fruit and score")
			cards[row[2]]=true
		if job<2:
			var offer=Stock.PICK[job].find(int(trial[1][job][0]))
			var slot=int(trial[1][job][1])
			choose(str(offer+1))
			choose("go")
			choose(str(slot+1))
			choose("go")
			test(t.job==job+1 and t.deck[slot]==int(trial[1][job][0]),"exact replacement")
			choose("stock")
			choose("close")
	test(t.mode=="won" and t.report.size()==3,"all three ready")
	completed+=1
	choose("go")
	test(t.deck==Stock.START and t.turn==1 and t.job==0,"retry same book")

func play():
	var routes=JSON.parse_string(FileAccess.get_file_as_string("res://tests/runs.json"))
	for size in SIZES:
		var count=visited
		exercise(size)
		for i in 4:replay(size,routes[i])
		print("Window ",size,"  sheet ",s.sheet,"  state visits=",visited-count)
	test(cards.size()==9,"all nine faces in use")
	print("Routes=",completed,"  visits=",visited,"  touch actions=",taps,"  targets=",actions)
	print("Labels=",labels,"  distinct text and point size pairs=",phrases.size(),"  faces=",cards.size())
	print("checks=",checks,"  failed=",errors)
	s.free()
	quit(0 if errors==0 else 1)
