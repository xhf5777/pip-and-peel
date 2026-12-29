extends SceneTree

# Run as an external SceneTree script, alongside either project.
# The only input to the game is a key, mouse or touch event.
var scene
var folder := ""
var record := false
var portrait := false
var frame := 0
var keys := 0
var presses := 0
var saved := 0
var paths := []
var finished := false
var picture: Image
var log_file: FileAccess
var viewport_size: Vector2i
var fast := false

func _initialize():
	go.call_deferred()

func check(value, detail):
	if value: return true
	if not finished:
		finished = true
		printerr("FAILED ", detail)
		quit(1)
	return false

func idle(count: int):
	if finished:return
	for j in (count if record else 1):
		await process_frame
		await RenderingServer.frame_post_draw
		if finished:return
		if record:
			picture = root.get_texture().get_image()
			var dest := folder.path_join("frames/f%05d.png"%frame)
			check(picture.save_png(dest)==OK,"write frame")
			frame += 1

func snap(tag: String, count=8):
	if finished:return
	await idle(count)
	if finished:return
	if not record:picture=root.get_texture().get_image()
	check(picture.get_size()==viewport_size, "viewport pixels")
	check(picture.save_png(folder.path_join(tag+".png"))==OK,"write "+tag)
	saved+=1
	var desc=[tag,scene.layout,scene.sheet]
	if "t" in scene:
		var t=scene.t
		desc.append_array([scene.dialog,t.mode,t.job+1,t.turn,t.total,t.ink,scene.selected+1,t.report])
	else:
		desc.append_array([scene.id,scene.chosen+1])
	log_file.store_line(str(desc))
	log_file.flush()
	paths.append([tag,frame])

func physical(action: String)-> Vector2:
	for area in scene.fields:
		if area[1]==action:
			return root.get_final_transform()*area[0].get_center()
	check(false, "missing target "+action+" in "+str(scene.fields))
	return Vector2.ZERO

func dispatch(ev):
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func key(code: int):
	if finished:return
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=code as Key
		e.pressed=down
		dispatch(e)
	keys+=1
	await idle(3)

func tap(action: String, abort=false):
	if finished:return
	var pos=physical(action)
	if finished:return
	for down in [true,false]:
		var e
		if portrait:
			e=InputEventScreenTouch.new()
			e.index=1
		else:
			e=InputEventMouseButton.new()
			e.button_index=MOUSE_BUTTON_LEFT
			e.global_position=pos
		e.pressed=down
		e.canceled=abort and not down
		e.position=pos
		dispatch(e)
		if down:check(scene.held==action,"target "+action+" at "+str(pos)+" got "+str(scene.held))
		await idle(2 if down else 4)
	presses+=1

func advance():
	await tap("end")
	if scene.dialog=="early":await tap("go")

func play(slot:int):
	if finished:return
	await tap(str(slot))
	await tap("go")

func rotate_window(size:Vector2i):
	root.size=size
	for i in 80:
		await process_frame
		await RenderingServer.frame_post_draw
		if root.size==size and scene.sheet==size:
			viewport_size=size
			return
	check(false,"window did not reflow to "+str(size))

func rotation_trial():
	if not check(viewport_size==Vector2i(390,844) and not record,"rotation starts in a 390 by 844 preview"):return
	if not check("t" in scene,"rotate the reference project"):return
	await tap("go")
	await tap("3")
	var table=scene.t
	var before=table.compact()
	var e=InputEventScreenTouch.new()
	e.index=3
	e.pressed=true
	e.position=physical("go")
	dispatch(e)
	await snap("down")
	if not check(scene.held=="go" and table.compact()==before,"down is not a print"):return
	await rotate_window(Vector2i(844,390))
	if finished:return
	var up=InputEventScreenTouch.new()
	up.index=3
	up.position=physical("go")
	up.pressed=false
	dispatch(up)
	await snap("landscape")
	if not check(table.compact()==before and scene.finger==-1 and scene.selected==2,"turn cancels old contact"):return
	await tap("go")
	await tap("4")
	await snap("next_block")
	if not check(table.total==7 and table.ink==1 and scene.selected==3,"landscape controls"):return
	await rotate_window(Vector2i(390,844))
	if finished:return
	await snap("portrait")
	if not check(table.total==7 and table.ink==1 and scene.selected==3,"turn keeps the pear"):return
	await tap("go")
	await snap("printed")
	if not check(table.total==12 and table.ink==0 and table.record.size()==2,"one print per release"):return
	done()


func go():
	var args=OS.get_cmdline_user_args()
	var idx=args.find("--out")
	if not check(idx>=0 and idx+1<args.size(),"Pass --out followed by a new, absolute directory."):return
	folder=args[idx+1]
	if not check(folder.is_absolute_path(),"Output must be absolute."):return
	if not check(DirAccess.make_dir_recursive_absolute(folder)==OK,"output directory"):return
	if not check(DirAccess.get_files_at(folder).is_empty() and DirAccess.get_directories_at(folder).is_empty(),"Choose an empty output folder."):return
	log_file=FileAccess.open(folder.path_join("states.txt"),FileAccess.WRITE)
	if not check(log_file!=null,"open log"):return
	record=args.has("--record")
	fast=args.has("--brief")
	if record:
		check(DirAccess.make_dir_recursive_absolute(folder.path_join("frames"))==OK,"frames")
	scene=load("res://shop.tscn").instantiate()
	root.add_child(scene)
	await idle(3)
	viewport_size=root.size
	portrait=scene.layout!="desk"
	print("Canvas ",viewport_size,"   sheet ",scene.sheet,"   layout ",scene.layout,"   touch=",portrait)
	if args.has("--rotate"):
		await rotation_trial()
		return
	if not "t" in scene:
		await snap("start",27)
		await key(KEY_TAB)
		await snap("focus",14)
		await tap("3")
		if not check(scene.chosen==2, "proof selected"):return
		await snap("select",25)
		await tap("plus")
		if not check(scene.id==413 and scene.chosen==-1, "proof next"):return
		await snap("next",22)
		await tap("1")
		if not check(scene.chosen==0,"proof new hand"):return
		await snap("first",20)
		await key(KEY_LEFT)
		if not check(scene.id==412 and scene.chosen==-1, "proof original"):return
		await key(KEY_4)
		if not check(scene.chosen==3, "keyboard choice"):return
		await snap("fourth",23)
		done()
		return
	await snap("cover",28)
	await key(KEY_TAB)
	await snap("focus",5)
	await tap("help")
	await snap("guide",24)
	await tap("motion")
	await snap("still",5)
	await tap("motion")
	await tap("close")
	await tap("go",true)
	if not check(scene.dialog=="home","cancelled open"):return
	await tap("go")
	var t=scene.t
	if not check(scene.dialog=="" and t.hand==[1,7,2,6],"exact opening"):return
	await snap("shop",25)
	await tap("3")
	await snap("fig",9)
	await tap("go")
	if not check(t.total==7 and t.ink==1, "7 / 1"):return
	await snap("bonus")
	await tap("4")
	await snap("pear")
	await tap("help")
	await key(KEY_E)
	await key(KEY_1)
	if not check(t.total==7 and t.ink==1 and scene.dialog=="help" and scene.selected==3,"modal guard"):return
	await snap("help")
	await tap("close")
	await tap("stock")
	await snap("stock")
	await tap("close")
	await tap("go")
	await snap("dry")
	await tap("1")
	await key(KEY_ENTER)
	if not check(t.total==12 and t.ink==0 and scene.warning!="", "denied 12 / 0"):return
	await snap("reject",18)
	await tap("undo")
	if not check(t.total==7 and t.ink==1, "undo"):return
	await snap("undo")
	await tap("reset")
	await snap("restart")
	await tap("close")
	if fast:
		done()
		return
	await play(4)
	await advance()
	await snap("fresh")
	await play(1)
	await play(2)
	await advance()
	await play(1)
	await play(4)
	if not check(t.mode=="pick" and t.total==36,"order 1"):return
	await snap("pick",10)
	await tap("2")
	await tap("go")
	await tap("back")
	if not check(t.mode=="pick" and t.picked==-1 and t.deck==scene.Stock.START,"cancel trade"):return
	await tap("1")
	await tap("go")
	await snap("swap")
	await tap("1")
	await snap("trade")
	await tap("go")
	await snap("plums")
	var route=[[[1,3],[1,2,4],[1,1,4],[1]],[[1,2,4,1],[3,4,4,4],[2]]]
	for job in 2:
		for shift in route[job].size():
			if shift>0:await advance()
			for slot in route[job][shift]:await play(slot)
		if job==0:
			if not check(t.mode=="pick" and t.total==47,"order 2"):return
			await snap("pick2")
			await tap("1")
			await tap("go")
			await tap("4")
			await snap("trade2")
			await tap("go")
			await snap("figs")
	if not check(t.report==[[36,3,6],[47,4,9],[56,3,9]] and t.mode=="won","scores"):return
	await snap("won",32)
	await tap("go")
	for turn in 4:
		await tap("end")
		if turn==0:await snap("confirm")
		if turn==3:await snap("final")
		await tap("go")
	if not check(t.mode=="lost" and t.total==0 and t.target()==34,"short by 34"):return
	await snap("lost",15)
	await tap("next")
	if not check(scene.dialog=="home" and scene.new_number==413,"next"):return
	await snap("again")
	done()

func done():
	if finished:return
	log_file.store_line("frames "+str(paths))
	log_file.close()
	print("DONE   screenshots=",saved,"  pointer actions=",presses,"  keys=",keys,"  frames=",frame)
	finished=true
	quit(0)

