extends RefCounted

const Stock=preload("res://stock.gd")
var number:int
var job:int
var mode:String
var deck:Array
var turn:int
var ink:int
var total:int
var last:int
var state:int
var bag:Array
var spent:Array
var hand:Array
var work:Array
var record:Array
var played:Array
var undo:Array
var mix:int
var picked:int
var report:Array

func _init(id:int=Stock.REF):
	start(id)

func start(id:int=Stock.REF):
	number=clampi(id,1,9999)
	deck=Stock.START.duplicate()
	job=0
	report=[]
	begin()

func begin():
	var order=Stock.ordered(job,number)
	bag=order[0]
	state=order[1]
	total=0
	turn=0
	record=[]
	played=[]
	mix=0
	spent=[]
	mode="play"
	picked=-1
	new_shift()

func new_shift():
	turn+=1
	hand=[-1,-1,-1,-1]
	work=[]
	undo=[]
	ink=Stock.CAP
	last=-1
	for i in hand.size():deal(i)

func deal(slot:int):
	if bag.is_empty() and not spent.is_empty():
		mix+=1
		bag=spent.duplicate()
		spent.clear()
		for i in range(bag.size()-1,0,-1):
			state=(state*173+41)%65521
			var j=state%(i+1)
			var k=bag[i]
			bag[i]=bag[j]
			bag[j]=k
	if not bag.is_empty():hand[slot]=bag.pop_front()

func target()->int:
	return Stock.GOALS[job]

func which(slot:int)->int:
	if slot<0 or slot>=4 or hand[slot]<0:return -1
	return deck[hand[slot]]

func forecast(slot:int)->Array:
	var symbol=which(slot)
	if symbol<0:return []
	var row=Stock.PLATES[symbol]
	var bonus=2 if last>=0 and row[1]!=last else 0
	return [row[2],row[3]+bonus,bonus,row[5],row[4]]

func allowed(slot:int)->bool:
	if mode!="play" or which(slot)<0:return false
	return forecast(slot)[0]<=ink

func can_act()->bool:
	for i in 4:
		if allowed(i):return true
	return false

func snapshot()->Array:
	return [turn,ink,total,last,state,mix,bag.duplicate(),spent.duplicate(),hand.duplicate(),work.duplicate(),record.duplicate(),played.duplicate()]

func restore()->bool:
	if mode!="play" or undo.is_empty():return false
	var a=undo.pop_back()
	turn=a[0]
	ink=a[1]
	total=a[2]
	last=a[3]
	state=a[4]
	mix=a[5]
	bag=a[6]
	spent=a[7]
	hand=a[8]
	work=a[9]
	record=a[10]
	played=a[11]
	return true

func press(slot:int)->bool:
	if not allowed(slot):return false
	undo.append(snapshot())
	var pos=hand[slot]
	var pic=deck[pos]
	var row=Stock.PLATES[pic]
	var pred=forecast(slot)
	ink=ink-pred[0]+pred[3]
	total+=pred[1]
	last=row[1]
	work.append(pos)
	hand[slot]=-1
	if pred[4]:deal(slot)
	played.append(pic)
	record.append([turn,slot,pic,pred[1],ink,total])
	if total>=target():
		undo=[]
		report.append([total,turn,record.size()])
		mode="won" if job==2 else "pick"
	return true

func end()->bool:
	if mode!="play":return false
	if turn==Stock.LIMIT:
		mode="lost"
		undo=[]
		return true
	spent.append_array(work)
	for pos in hand:
		if pos>=0:spent.append(pos)
	new_shift()
	return true

func choose(index:int)->bool:
	if mode!="pick" or index<0 or index>=3:return false
	picked=Stock.PICK[job][index]
	mode="swap"
	return true

func back()->bool:
	if mode!="swap":return false
	picked=-1
	mode="pick"
	return true

func trade(pos:int)->bool:
	if mode!="swap" or pos<0 or pos>=deck.size():return false
	deck[pos]=picked
	job+=1
	begin()
	return true

func location(pos:int)->String:
	if pos in hand:return "In hand"
	if pos in bag:return "Draw"
	if pos in work:return "Pressed"
	if pos in spent:return "Recycle"
	return "Missing"

func compact()->Array:
	return [number,job,mode,deck.duplicate(),picked,report.duplicate(true),snapshot(),undo.duplicate(true)]
