extends SceneTree

const Logic=preload("res://table.gd")
const Stock=preload("res://stock.gd")
const Shop=preload("res://shop.tscn")
var n=0
var fails=0
var trials=[]
var screen
var shuffles=0
var impressions=0
var visits=0
var controls=0
var labels=0
var face_uses=[0,0,0,0,0,0,0,0,0]
var checks=[]
var events=0

func _initialize():suite.call_deferred()

func ok(condition,details:String):
	n+=1
	if condition:return
	fails+=1
	if fails<8:print("FAILED ",details)

func int_list(a:Array)->Array:
	return a.map(func(x):return int(x))

func finish(section:String):
	print(section,"  checks=",n,"  failed=",fails)
	checks.append(section)

func account(t):
	var all=t.bag+t.work+t.spent
	for v in t.hand:
		if v!=-1:all.append(v)
	all.sort()
	return all==range(8) and t.deck.size()==8 and t.hand.size()==4 and t.ink>=0 and t.ink<=3

func opening():
	var t=Logic.new()
	ok(t.hand==[1,7,2,6] and t.bag==[5,3,0,4] and t.state==51220,"0412 shuffle")
	ok(t.number==412 and t.mode=="play" and t.last==-1,"initial")
	ok(t.ink==3 and t.turn==1 and t.total==0 and t.target()==34,"press clean")
	var copy=t.compact()
	for i in [-12,-1,4,8,90]:
		ok(not t.press(i) and not t.allowed(i) and t.forecast(i).is_empty(),"no out of range")
		ok(t.compact()==copy,"rejection is pure")
	ok(not t.back() and not t.choose(0) and not t.trade(0) and not t.restore(),"phase gate")
	ok(t.compact()==copy,"operation guard")
	ok(t.press(2) and t.total==7 and t.ink==1,"fig first")
	ok(t.forecast(3)==[1,5,2,0,false],"pear after fig")
	ok(not t.press(2) and t.total==7 and t.hand[2]==-1,"no repeat")
	ok(t.press(3) and t.total==12 and t.ink==0,"two prints")
	ok(not t.press(0) and t.total==12 and t.last==0,"ink reject")
	ok(t.restore() and t.restore() and t.compact()==copy,"restore opening")
	ok(t.press(0) and t.hand[0]==5 and t.total==2 and t.ink==2,"draw back to slot")
	ok(t.press(1) and t.total==4 and t.hand[1]==3,"matching family gets zero bonus")
	ok(t.end() and t.last==-1 and t.ink==3 and t.turn==2 and not t.restore(),"turn gate")
	ok(t.mix==1 and account(t),"recycle")
	t.start(412)
	ok(t.compact()==copy,"same number")
	t.deck[2]=5
	t.ink=1
	var before=t.compact()
	ok(not t.press(2) and before==t.compact(),"refund cannot prepay")
	t.ink=2
	ok(t.press(2) and t.ink==1 and t.total==10,"refund after cost")
	t.start(412)
	t.deck[1]=4
	t.ink=0
	ok(t.can_act() and t.press(0) and t.total==3 and t.ink==0,"free block on dry press")
	t.start(412)
	t.work=t.bag.duplicate()
	t.bag.clear()
	ok(t.press(0) and t.hand[0]==-1 and t.mix==0 and account(t),"do not recycle current work")
	t.start(412)
	t.spent=t.bag.duplicate()
	t.bag.clear()
	before=t.compact()
	ok(t.press(0) and t.mix==1 and t.state!=before[6][4],"shuffle during action")
	var after=t.compact()
	ok(t.restore() and before==t.compact(),"restore shuffle")
	ok(t.press(0) and t.compact()==after,"same redraw")
	finish("R1-R3  Shuffle, refund, undo and boundaries")

func no_sales():
	var t=Logic.new(0)
	ok(t.number==1,"minimum")
	t.start(12003)
	ok(t.number==9999,"maximum")
	for i in 4:
		ok(t.turn==i+1 and account(t) and t.mode=="play","four shifts")
		ok(t.end(),"end allowed")
	ok(t.turn==4 and t.total==0 and t.mode=="lost" and t.report.is_empty(),"miss by 34")
	var guard=t.compact()
	ok(not t.press(2) and not t.restore() and not t.end() and guard==t.compact(),"loss is final")
	t.start(412)
	t.total=27
	t.turn=4
	ok(t.press(2) and t.mode=="pick" and t.total==34,"exact target on last shift")
	ok(not t.choose(3) and not t.choose(-1) and not t.restore() and not t.end(),"choose bounds")
	ok(t.choose(2) and t.picked==5 and t.mode=="swap","new block")
	ok(not t.trade(8) and not t.trade(-2) and t.back() and t.mode=="pick" and t.picked==-1,"cancel exchange")
	ok(t.choose(0) and t.trade(5) and t.deck==[0,1,2,0,1,3,0,1],"swap one")
	ok(t.mode=="play" and t.target()==45 and t.turn==1 and t.ink==3 and t.total==0,"clean job")
	finish("R4-R5  Failure, last shift, swap and reset")

func full_books():
	for trial in trials:
		var t=Logic.new(int(trial[0]))
		for job in 3:
			var route=trial[2][job]
			ok(t.mode=="play" and t.job==job and t.target()==[34,45,56][job],"poster target")
			for item in route:
				var row=int_list(item)
				if t.turn<row[0]:ok(t.end(),"next shift")
				ok(t.turn==row[0] and t.which(row[1])==row[2] and t.allowed(row[1]),"face and turn")
				var predicted=t.forecast(row[1])
				ok(predicted.size()==5 and predicted[1]==row[3],"preview")
				ok(t.press(row[1]),"committed")
				ok(t.record.back()==row and t.total==row[5] and t.ink==row[4],"exact row")
				ok(account(t),"eight positions, exactly once")
				face_uses[row[2]]+=1
				impressions+=1
			ok(t.total>=t.target() and t.report.size()==job+1,"target reached")
			ok(t.mode==("pick" if job<2 else "won"),"automatic completion")
			ok(not t.restore() and not t.press(0) and not t.end(),"locked job")
			shuffles+=t.mix
			if job<2:
				var swap=int_list(trial[1][job])
				var next=t.deck.duplicate()
				next[swap[1]]=swap[0]
				ok(t.choose(swap[0]-3*(job+1)) and t.trade(swap[1]),"choice and discard")
				ok(next==t.deck and account(t) and t.turn==1 and t.total==0,"new edition")
		ok(t.report.size()==3 and t.mode=="won","book filled")
	for k in face_uses:ok(k>0,"all nine faces seen")
	print("books=",trials.size(),"  prints=",impressions,"  recycles=",shuffles,"  face counts=",face_uses)
	finish("R1-R5  Independent print by print replay")

func inspect():
	visits+=1
	var font=ThemeDB.fallback_font
	for op in screen.ui.ops:
		if op[0]=="t":
			var width=font.get_string_size(op[2],HORIZONTAL_ALIGNMENT_LEFT,-1,op[3]).x
			var budget=op[5] if op[5]>0 else op[6]
			ok(budget==0 or width<=budget,"text budget "+op[2])
			ok(op[1][0]>=0 and op[1][0]+width<=1280 and op[1][1]>op[3] and op[1][1]+op[3]*.35<=800,"safe area")
			labels+=1
		elif op[0]=="p":
			var pts=PackedVector2Array()
			for q in op[1]:pts.append(Vector2(q[0],q[1]))
			ok(Geometry2D.triangulate_polygon(pts).size()>=3,"valid drawing")
	for f in screen.fields:
		controls+=1
		ok(Rect2(0,0,1280,800).encloses(f[0]) and minf(f[0].size.x,f[0].size.y)>=50,"control extent")
		ok(screen.at(f[0].get_center())==f[1],"control target")
		for other in screen.fields:
			if other!=f:ok(not other[0].intersects(f[0]),"separate targets")

func key(code:int,repeated=false):
	var k=InputEventKey.new()
	k.keycode=code as Key
	k.pressed=true
	k.echo=repeated
	screen._input(k)
	k.pressed=false
	screen._input(k)
	events+=1

func click(name:String,input:int):
	var codes={"go":KEY_ENTER,"end":KEY_E,"undo":KEY_U,"back":KEY_ESCAPE,"help":KEY_H,"stock":KEY_D,"reset":KEY_R,"close":KEY_ESCAPE,"next":KEY_N}
	if input==0:
		if name.is_valid_int():key(KEY_1+int(name)-1)
		else:key(codes[name])
	else:
		var found=false
		for field in screen.fields:
			if field[1]!=name:continue
			found=true
			var ev
			if input==1:
				ev=InputEventMouseButton.new()
				ev.button_index=MOUSE_BUTTON_LEFT
			else:
				ev=InputEventScreenTouch.new()
				ev.index=2
			ev.pressed=true
			ev.position=field[0].get_center()
			screen._input(ev)
			ev.pressed=false
			screen._input(ev)
			events+=1
			break
		ok(found,"missing button "+name)
	inspect()

func guarded():
	inspect()
	key(KEY_LEFT)
	ok(screen.new_number==411,"previous")
	key(KEY_RIGHT)
	key(KEY_TAB)
	ok(screen.focus_index==0,"keyboard focus")
	key(KEY_ENTER)
	ok(screen.new_number==411,"tab activate")
	key(KEY_RIGHT)
	click("help",1)
	click("close",2)
	click("go",0)
	var t=screen.t
	var a=t.compact()
	click("3",0)
	key(KEY_ENTER,true)
	ok(a==t.compact() and screen.selected==2,"echo ignored")
	click("go",0)
	inspect()
	ok(t.total==7 and t.ink==1 and screen.selected==-1,"press first")
	key(KEY_ENTER)
	ok(t.total==7,"enter does not replay")
	click("4",1)
	key(KEY_H)
	var b=t.compact()
	key(KEY_3)
	key(KEY_E)
	key(KEY_R)
	ok(t.compact()==b and screen.dialog=="help","modal help")
	click("close",1)
	click("stock",2)
	key(KEY_U)
	key(KEY_E)
	ok(t.compact()==b and screen.dialog=="stock","modal stock")
	click("close",0)
	click("go",2)
	ok(t.total==12 and t.ink==0,"touch commit")
	key(KEY_1)
	key(KEY_ENTER)
	inspect()
	ok(t.total==12 and screen.warning!="" and t.hand[0]==1,"warning")
	click("undo",1)
	click("undo",0)
	ok(t.compact()==a,"undo to beginning")
	click("end",1)
	click("close",2)
	ok(t.compact()==a and screen.dialog=="","cancel early")
	click("reset",1)
	click("close",0)
	ok(t.compact()==a and screen.dialog=="","cancel reset")
	for i in 4:
		click("end",i%3)
		click("go",i%3)
	ok(t.mode=="lost" and t.turn==4,"visible loss")
	click("next",2)
	ok(screen.new_number==413 and screen.dialog=="home","next number")
	key(KEY_LEFT)
	click("go",1)
	ok(t.compact()==a,"retry")
	finish("R5  Input, loss and overlays")

func replay(input:int):
	var trial=trials[0]
	var t=screen.t
	for j in 3:
		for item in trial[2][j]:
			var row=int_list(item)
			if t.turn<row[0]:
				click("end",input)
				if screen.dialog=="early":click("go",input)
			var old=t.compact()
			click(str(row[1]+1),input)
			ok(t.compact()==old and screen.selected==row[1],"selection preview")
			click("go",input)
			ok(t.record.back()==row,"visible game matches table")
		if j<2:
			var pos=int(trial[1][j][1])+1
			click("2",input)
			click("go",input)
			click("back",input)
			ok(t.mode=="pick" and t.picked==-1,"back reopens choice")
			click("1",input)
			click("go",input)
			click(str(pos),input)
			click("go",input)
	ok(t.report==[[36,3,6],[47,4,9],[56,3,9]] and t.mode=="won","0412 market day")
	print(["keys","mouse","touch events"][input],"  ",t.report)
	click("go",input)
	ok(t.mode=="play" and t.number==412 and t.deck==Stock.START,"play same book")
	finish("R2-R5  "+["Keys","Mouse","Touch"][input])

func suite():
	trials=JSON.parse_string(FileAccess.get_file_as_string("res://tests/runs.json"))
	ok(trials.size()==604,"exact trial count")
	opening()
	no_sales()
	full_books()
	screen=Shop.instantiate()
	root.add_child(screen)
	await process_frame
	guarded()
	for i in 3:replay(i)
	print("frames=",visits,"  fields=",controls,"  labels=",labels,"  events=",events)
	print("groups=",checks.size()," checks=",n," failed=",fails)
	quit(0 if fails==0 else 1)
