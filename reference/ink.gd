extends RefCounted
const Stock=preload("res://stock.gd")
const PAPER="fff2cf"
const IVORY="fff8df"
const NIGHT="341b33"
const INK="462039"
const RULE="bda47c"
const DUST="e1c699"
const SUN="ffca54"
const GLOW="f48c5a"
const LEAF="244a38"
const STEM="493025"
const TONIC=["b1bd43","c94042","8a3864"]
const DARK=["667325","8f2442","662449"]
const LIGHT=["e7ea84","fa9766","ee9279"]
var ops:=[]
var targets:=[]
var u
var t
var ox:=0.0
var oy:=0.0
var sc:=1.0
var ca:=1.0
var sa:=0.0

func rect(x,y,w,h,c):
	if w>0 and h>0:ops.append(["r",[x,y,w,h],c])

func cut(x,y,w,h,c,d=8):
	ops.append(["p",[[x+d,y],[x+w-d,y],[x+w,y+d],[x+w,y+h-d],[x+w-d,y+h],[x+d,y+h],[x,y+h-d],[x,y+d]],c])

func txt(x,y,word,sz,c,width=0,limit=0):
	ops.append(["t",[x,y],str(word),sz,c,width,limit])

func line(x,y,a,b,w,c):
	ops.append(["l",[x,y],[a,b],w,c])

func spot(x,y,r,c):
	ops.append(["c",[x,y],r,c])

func aim(x,y,w,h,action)->bool:
	var i=targets.size()
	targets.append([Rect2(x,y,w,h),action])
	return u.active==action or u.hover==action or u.focus_index==i

func button(x,y,w,h,act,s,fill=INK,fg=PAPER,sz=19,enabled=true):
	if not enabled:
		cut(x,y,w,h,RULE,6)
		cut(x+2,y+2,w-4,h-4,"f3e5c2",5)
		txt(x,y+0.5*h+sz*0.34,s,sz,"694731",w)
		return
	var hi=aim(x,y,w,h,act)
	if hi:
		cut(x-3,y-3,w+6,h+6,SUN,7)
		cut(x-1,y-1,w+2,h+2,NIGHT,7)
	if u.active==act:
		y+=3
		h-=3
		fill=INK if fill==LEAF else LEAF
		fg=IVORY
	cut(x,y,w,h,fill,6)
	if hi:rect(x+11,y+h-7,w-22,2,fg)
	txt(x,y+0.5*h+sz*0.34,s,sz,fg,w)

func at(x,y,k,tilt=0.0):
	ox=x
	oy=y
	sc=k
	ca=cos(tilt)
	sa=sin(tilt)

func pt(x,y)->Array:
	return [ox+sc*(x*ca-y*sa),oy+sc*(x*sa+y*ca)]

func poly(a,c):
	var p=[]
	for i in range(0,a.size(),2):p.append(pt(a[i],a[i+1]))
	ops.append(["p",p,c])

func stroke(a,b,c,d,w,col):
	ops.append(["l",pt(a,b),pt(c,d),maxf(0.7,sc*w),col])

func oval(x,y,w,h,c,theta=0.0,n=28):
	var p=[]
	for i in n:
		var a=TAU*i/n
		var v=w*cos(a)
		var z=h*sin(a)
		p.append(pt(x+cos(theta)*v-sin(theta)*z,y+sin(theta)*v+cos(theta)*z))
	ops.append(["p",p,c])

func leaf(x,y,s,dir):
	var a=dir*s
	poly([x,y,x+19*a,y-19*s,x+37*a,y-23*s,x+60*a,y-18*s,x+43*a,y-4*s,x+19*a,y+1*s],LEAF)
	stroke(x,y,x+45*a,y-14*s,1.6,PAPER)
	for i in 3:stroke(x+(12+8*i)*a,y-(4+2*i)*s,x+(16+8*i)*a,y-(11+3*i)*s,1,PAPER)

func specimen(f:int,x,y,scale,tilt=0.0):
	at(x,y,scale,tilt)
	var skin=TONIC[f]
	var shade=DARK[f]
	var light=LIGHT[f]
	if f==0:
		poly([-3,-39,-9,-64,-18,-75,-12,-78,-3,-67,1,-42],STEM)
		leaf(-6,-62,1,1)
		pear(1.02,1.03,1,2,shade)
		pear(1.0,1.0,0,0,skin)
		pear(.78,.93,-4,-2,light)
		poly([1,-48,10,-44,16,-18,27,-1,34,16,31,32,20,42,5,46,-5,41,-9,31,-8,12,-3,-4],PAPER)
		oval(9,18,2.7,6.4,STEM,0.45,12)
		oval(1,16,2.4,5.2,STEM,-0.3,12)
		for i in 5:stroke(-32+i*4,34+i*2,-26+i*4,36+i*2,1.4,shade)
		for i in 11:
			var a=TAU*i/11
			oval(-21+9*cos(a),6+14*sin(a),.85,1.3,shade,0.0,8)
	elif f==1:
		poly([0,-29,2,-48,7,-63,12,-60,6,-43,3,-27],STEM)
		leaf(6,-53,0.98,-1)
		oval(0,6,48,50,shade)
		oval(-1,1,47,49,skin)
		oval(-8,0,35,45,light,0.11)
		oval(-1,3,36,43,skin,-0.04)
		oval(8,5,31,39,SUN,-0.08)
		oval(8,4,27,35,LIGHT[1],-0.09)
		for i in 17:
			var a=i*TAU/17
			stroke(9+14*cos(a),4+21*sin(a),8+25*cos(a),4+32*sin(a),1.3,"ffe5a2")
		oval(7,5,11,20,"ffda94",0.09)
		oval(8,6,8,16,STEM,0.13)
		stroke(9,-6,8,9,1.8,GLOW)
		for i in 4:stroke(-38+i*3,-11-i*4,-33+i*3,-19-i*4,1.3,IVORY)
	else:
		poly([-7,-36,-11,-58,-8,-69,-1,-66,2,-41],LEAF)
		fig(1.04,1.03,shade,0,2)
		fig(1.0,1.0,skin,0,0)
		fig(.86,.91,PAPER,0,2)
		fig(.75,.79,light,0,5)
		fig(.66,.64,"bb3e43",0,9)
		for i in 32:
			var a=i*2.39996
			var d=sqrt((i+1.0)/32.0)
			var q=26.0*d*cos(a)
			var v=14+27*d*sin(a)
			oval(q,v,1.1,2.8,SUN if i%2 else IVORY,a-1.4,9)
		for i in 4:stroke(-8.0+i*3,-26+i*2,-6+i*3,-12+i*1.8,1.2,IVORY)

func pear(a,b,h,k,c):
	var p=[]
	for i in 48:
		var r=TAU*i/48
		var w=43*(1-0.38*cos(r)-0.22*exp(-pow((cos(r)-0.55)/0.4,2)))
		p.append(pt(h+a*w*sin(r),k+b*(-56*cos(r)+4*sin(r*2))))
	ops.append(["p",p,c])

func fig(a,b,c,h,k):
	var p=[]
	for i in 48:
		var r=TAU*i/48
		var w=44*(1-0.22*cos(r)-0.67*pow(maxf(0.0,cos(r)),2))
		p.append(pt(h+a*w*sin(r)-6*cos(r),k+b*(-55*cos(r)+3*sin(2*r))))
	ops.append(["p",p,c])

func mark(x,y,r,col):
	at(x,y,r,0.07)
	poly([0,-1,.24,-.23,1,0,.24,.23,0,1,-.24,.23,-1,0,-.24,-.23],col)

func home():
	rect(0,0,1280,800,PAPER)
	line(49,61,512,61,3,NIGHT)
	txt(50,99,"FRUIT MARKET    /    PRINT WORKS",19,INK,0,440)
	mark(500,91,11,INK)
	crest(48,157,461)
	line(50,285,511,285,2,NIGHT)
	txt(49,349,"Three orders by dusk.",36,NIGHT,0,463)
	txt(51,399,"You have four shifts to print each poster.",21,INK,0,483)
	txt(51,434,"Swap one block between orders.",21,INK,0,485)
	txt(51,530,"Order book",22,INK)
	button(262,490,60,58,"minus","−",DUST,INK,25)
	txt(326,529,"%04d"%u.new_number,25,INK,116)
	button(450,490,60,58,"plus","+",DUST,INK,24)
	button(51,577,459,75,"go","Start printing     /     Enter",LEAF,IVORY,24)
	button(51,670,287,61,"help","How to play   /   H",DUST,INK,20)
	button(350,670,160,61,"motion","Motion "+("off" if u.quiet else "on"),DUST,INK,18)
	rect(563,0,717,800,NIGHT)
	rect(601,40,639,720,"db5d40")
	rect(610,49,621,702,SUN)
	rect(620,59,601,682,IVORY)
	for k in 9:
		spot(662+64*k,94,6,INK)
		spot(662+64*k,704,6,INK)
	for i in 2:
		for j in 2:tack(642+557*i,80+640*j,1.3,INK)
	bouquet(921,366,1.015)
	rect(687,603,468,63,INK)
	txt(687,645,"FRUITS   DE   SAISON",29,PAPER,468)


func header():
	rect(0,0,1280,800,PAPER)
	crest(39,29,182)
	line(249,25,249,68,2,RULE)
	txt(276,55,"BOOK   %04d    /    POSTER   %d   OF   3"%[t.number,t.job+1],19,INK,0,479)
	button(762,19,159,53,"stock","Blocks   D",DUST,INK)
	button(932,19,142,53,"help","Rules   H",DUST,INK)
	button(1085,19,155,53,"reset","Restart   R",DUST,INK)
	rect(38,89,1202,2,NIGHT)

func poster(x,y,w,h):
	var f=t.job
	cut(x,y,w,h,NIGHT,12)
	rect(x+10,y+10,w-20,h-20,IVORY)
	var cx=x+w/2.0
	var cy=y+h*0.413
	var k=minf(w/372.0,h/561.0)
	spot(cx,cy,135*k,[SUN,"ffbf78","f7be87"][f])
	for i in 11:
		var r=i*TAU/11-PI*.5
		mark(cx+146*k*cos(r),cy+145*k*sin(r),(5+5*(i%2))*k,INK)
	specimen(f,cx,cy+7*k,(1.76+.12*settle())*k,-.24)
	ribbon(cx,y+h*.681,k)
	for j in 2:
		rect(x+28,y+25+j*(h-52),w-56,2,INK)
	txt(x,y+0.109*h,"FRESH FROM THE MARKET",17,INK,w)
	txt(x,y+h*.792,Stock.JOBS[f].to_upper(),int(43*k),INK,w)
	var count=minf(1.0,float(t.total)/t.target())
	rect(x+38,y+h*.842,w-76,13,DUST)
	rect(x+38,y+h*.842,(w-76)*count,13,LEAF)
	txt(x,y+h*.922,"%02d / %02d prints"%[t.total,t.target()],21,INK,w)

func card(x,y,w,h,face,key,small=false):
	var hot=aim(x,y,w,h,str(key+1))
	var high=(key==u.selected)
	var c=Stock.PLATES[face]
	var usable=t.allowed(key) if t.mode=="play" else true
	var accent=LEAF if usable else INK
	if high or hot:cut(x-5,y-5,w+10,h+10,SUN if hot else LEAF)
	cut(x,y,w,h,accent if high else NIGHT)
	cut(x+3,y+3,w-6,h-6,IVORY if usable else "eedfbd",6)
	if high:cut(x+7,y+7,w-14,h-14,"fff0b5",4)
	spot(x+27,y+27,16,NIGHT if not high else LEAF)
	txt(x+11,y+33,key+1,17,PAPER,32)
	txt(x+w-91,y+34,"%d ink"%c[2],17,INK,79)
	specimen(c[1],x+w/2,y+(111 if small else 137),(0.82 if small else 1.02),0.15 if key%2 else -0.18)
	var base=199 if small else 239
	txt(x,y+base,c[0],22,INK,w)
	line(x+15,y+base+16,x+w-15,y+base+16,1,RULE)
	var n=t.forecast(key)[1] if t.mode=="play" else c[3]
	txt(x,y+base+52,"+%d prints"%n,21,LEAF if usable else INK,w)
	var extra=(c[6] if c[6]!="" else "Base block") if usable else "Need more ink"
	if usable and t.mode=="play" and t.forecast(key)[2]>0:
		extra="Includes bonus" if c[6]=="" else c[6]
	txt(x,y+base+85,extra,16,INK,w)
	if high:
		rect(x+23,y+h-13,w-46,4,LEAF)
		tick(x+w/2,y+26,1.0,LEAF)

func desk():
	header()
	poster(38,118,337,557)
	rect(38,696,337,64,INK)
	txt(38,736,"Draw %d    /    Recycle %d"%[t.bag.size(),t.spent.size()],19,PAPER,337)
	txt(410,155,"Shift   %d / 4"%t.turn,28,NIGHT)
	txt(642,152,"Ink",22,INK)
	for i in 3:
		spot(707+i*35,145,13,INK if i<t.ink else RULE)
		if i>=t.ink:spot(707+i*35,145,9,PAPER)
	txt(810,152,"%d / 3"%t.ink,20,INK)
	txt(924,151,"Last    "+("None" if t.last<0 else Stock.FRUITS[t.last]),20,INK,0,276)
	for i in 4:
		var x=410+i*212
		var f=t.which(i)
		if f>=0:
			card(x,189,193,361,f,i)
		else:
			cut(x,189,193,361,DUST)
			cut(x+2,191,189,357,PAPER)
			mark(x+96,351,17,RULE)
			txt(x,406,"Empty",19,STEM,193)
	line(410,579,1239,579,1,RULE)
	var title=""
	var note=""
	if u.selected>=0:
		var pred=t.forecast(u.selected)
		var name=Stock.PLATES[t.which(u.selected)][0]
		title="%s   +%d   /   %d ink"%[name,pred[1],pred[0]]
		if pred[2]>0:note="Includes 2 extra prints for changing fruit."
		elif t.last<0:note="Change fruit on the next print to earn 2 extra."
		else:note="Same fruit. No extra prints."
		if not t.allowed(u.selected):note="Not enough ink for this block. Try another or end the shift."
	elif not t.can_act():
		title="Out of ink." if t.ink==0 else "No block fits."
		note="Undo a print or end the shift." if t.turn<4 else "Undo a print or close this order."
	else:
		title="Choose a block    /    1 to 4"
		note="Change fruit for 2 extra prints. Each block shows the total."
		if t.record.size()>0 and t.record.back()[0]==t.turn:
			var row=t.record.back()
			title="%s printed    +%d    /    %d to go"%[Stock.PLATES[row[2]][0],row[3],t.target()-t.total]
	if u.selected>=0 and t.allowed(u.selected):
		var gain=t.forecast(u.selected)
		title+="      %d to %d prints"%[t.total,t.total+gain[1]]
	if u.warning!="":note=u.warning
	txt(411,621,title,24,INK,0,803)
	txt(411,652,note,18,INK,0,803)
	button(411,688,340,72,"go","Print   /   Enter",LEAF,IVORY,22,t.allowed(u.selected))
	button(766,688,167,72,"undo","Undo   U",DUST,INK,20,not t.undo.is_empty())
	button(949,688,290,72,"end","End shift    E" if t.turn<4 else "Close order    E",NIGHT,PAPER,21)

func reward():
	header()
	poster(38,131,335,598)
	txt(423,161,Stock.JOBS[t.job]+" delivered.",42,LEAF)
	txt(423,211,"Pick a block for the "+Stock.JOBS[t.job+1].to_lower()+" poster. Next target   "+str(Stock.GOALS[t.job+1])+".",24,NIGHT,0,785)
	for i in 3:card(427+i*275,249,254,351,Stock.PICK[t.job][i],i)
	txt(427,655,"It will replace one block in your set of eight." if u.warning=="" else u.warning,19,INK)
	button(427,685,802,70,"go","Choose what to replace    /    Enter",LEAF,PAPER,22,u.selected>=0)

func drawer(swap:bool):
	if swap:header()
	else:
		rect(0,0,1280,800,NIGHT)
		cut(26,26,1228,748,PAPER,15)
		txt(74,105,"Your eight blocks",41,NIGHT)
		button(982,58,224,59,"close","Return   /   Esc",NIGHT,PAPER)
	if swap:
		var new=Stock.PLATES[t.picked]
		txt(73,162,"Make room for "+new[0],27,NIGHT,0,560)
		txt(692,158,"%d ink    +%d prints    %s"%[new[2],new[3],new[6]],21,LEAF,0,488)
	else:
		txt(73,162,"Each block keeps its number when you swap it.",24,NIGHT,0,1120)
	for i in 8:
		var x=71+(i%4)*286
		var y=204+int(i/4)*206
		var id=t.deck[i]
		var c=Stock.PLATES[id]
		var hot=false
		var high=swap and u.selected==i
		if swap:hot=aim(x,y,264,186,str(i+1))
		if hot or high:cut(x-5,y-5,274,196,SUN if hot else LEAF)
		cut(x,y,264,186,INK)
		cut(x+2,y+2,260,182,IVORY if not high else "fff0b5")
		txt(x+14,y+32,"%02d"%(i+1),17,INK)
		specimen(c[1],x+50,y+92,.59,-.16)
		txt(x+99,y+47,c[0],20,NIGHT,0,153)
		txt(x+99,y+82,"%d ink    +%d"%[c[2],c[3]],17,INK,0,154)
		txt(x+99,y+110,c[6] if c[6]!="" else "Base block",16,INK,0,154)
		line(x+15,y+135,x+249,y+135,1,RULE)
		txt(x,y+165,t.location(i) if not swap else ("Replace" if high else "Old block"),17,INK,264)
	if swap:
		var s="Choose an old block with 1 to 8." if u.selected<0 else "Replace %s at %02d with %s"%[Stock.PLATES[t.deck[u.selected]][0],u.selected+1,Stock.PLATES[t.picked][0]]
		txt(72,663,s if u.warning=="" else u.warning,23,INK,0,1107)
		button(72,689,310,65,"back","Back   /   Esc",DUST,INK)
		button(404,689,787,65,"go","Replace and start next poster   /   Enter",LEAF,IVORY,21,u.selected>=0)
	else:
		txt(72,672,"Draw   %d       In hand   %d       Pressed   %d       Recycle   %d"%[t.bag.size(),4-t.hand.count(-1),t.work.size(),t.spent.size()],21,INK)
		txt(72,720,"At the end of a shift, pressed and unused blocks enter the recycle pile.",19,INK,0,1096)

func guide():
	rect(0,0,1280,800,LEAF)
	cut(51,44,1178,712,PAPER,15)
	txt(105,135,"Making a market poster",46,INK)
	line(104,173,1170,173,2,INK)
	for i in 3:
		var x=106+i*361
		specimen(i,x+139,284,1.02,-.18+i*.19)
		txt(x,408,["01   Load the press","02   Change fruit","03   Replace a block"][i],24,INK,0,340)
		var sentences=[
			["Pick a card, then Print.","Start each shift with 3 ink.","Draw refills the same slot.","Pay before getting ink back."],
			["Switch fruit to gain 2 more.","Previews include the bonus.","Undo works this shift only.","End shift to draw a new hand."],
			["Hit the target in 4 shifts.","Choose one upgrade.","Trade away an old block.","Fill all 3 orders to finish."]
		][i]
		for j in 4:txt(x,464+31*j,sentences[j],19,INK,0,342)
	line(104,605,1170,605,1,RULE)
	txt(104,660,"Number keys select. Enter confirms. Esc goes back.",20,INK,0,625)
	txt(104,698,"Tab moves focus. M toggles motion.",18,INK)
	button(752,641,181,68,"motion","Motion "+("off" if u.quiet else "on")+"   M",DUST,INK,18)
	button(948,641,222,68,"close","Return   /   Esc",LEAF,PAPER,21)

func confirm():
	rect(0,0,1280,800,NIGHT)
	cut(161,180,958,433,PAPER,14)
	var reset=u.dialog=="reset"
	specimen(t.job,1022,275,.68,-.12)
	txt(227,300,"Restart the book?" if reset else ("Close the last shift?" if t.turn==4 else "Finish this shift?"),41,NIGHT,0,713)
	var phrase="You will lose the current set of blocks." if reset else ("You can still print. Closing now ends the run." if t.turn==4 else "You can still print. The next shift starts with a new hand.")
	txt(228,387,phrase,23,INK,0,832)
	button(228,468,343,74,"close","Keep playing   Esc",DUST,NIGHT,22)
	button(589,468,448,74,"go","Restart   Enter" if reset else ("Close order   Enter" if t.turn==4 else "End shift   Enter"),LEAF,IVORY,22)

func finish():
	rect(0,0,1280,800,PAPER)
	var won=t.mode=="won"
	poster(59,83,398,634)
	txt(529,128,"ORDER BOOK    /    %04d"%t.number,19,INK)
	txt(525,223,"Market day!" if won else "Out of time.",59,NIGHT)
	var s="All three orders are ready for market." if won else "%s needed %d more prints."%[Stock.JOBS[t.job],t.target()-t.total]
	txt(530,288,s,23,INK)
	for i in 3:
		line(528,351+73*i,1204,351+73*i,1,RULE)
		txt(532,397+73*i,Stock.JOBS[i],23,NIGHT)
		if i<t.report.size():
			txt(756,397+73*i,"%d / %d"%( [t.report[i][0],Stock.GOALS[i]] ),22,NIGHT)
			txt(931,397+73*i,"%d shifts"%t.report[i][1],20,LEAF)
			txt(1094,397+73*i,"Ready",20,LEAF)
		elif i==t.job:
			txt(756,397+73*i,"%d / %d"%[t.total,t.target()],22,NIGHT)
			txt(1094,397+73*i,"Short",20,INK)
		else:txt(756,397+73*i,"Not started",20,INK)
	button(528,627,315,75,"go","Retry   /   Enter",LEAF,PAPER,22)
	button(866,627,338,75,"next","Next book   /   N",INK,PAPER,22)

# Split a short landscape sheet at the binding. On a tall sheet the two
# halves stack, leaving the press and undo actions within reach.
var spine:=0.0
var short:=false
var height:=0.0
var spread:=0.0
var page:=0.0

func settle() -> float:
	return pow(clampf(u.mark_time/.18,0.0,1.0),2.0) if not u.quiet else 0.0

func tick(x,y,k,c):
	line(x-8*k,y,x-2*k,y+6*k,3*k,c)
	line(x-2*k,y+6*k,x+8*k,y-7*k,3*k,c)

func ribbon(x,y,k):
	# Every confirmed print earns one small fruit-coloured impression.
	if t.record.is_empty():
		tack(x-28*k,y,k,INK)
		line(x-14*k,y,x+14*k,y,1,INK)
		tack(x+28*k,y,k,INK)
		return
	var n=t.record.size()
	var d=minf(21*k,230*k/n)
	for j in n:
		var f=Stock.PLATES[t.record[j][2]][1]
		var pulse=settle() if j==n-1 else 0.0
		var cx=x+(j-(n-1)*.5)*d
		var size=minf(d*.39,7*k)*(1.0+.6*pulse)
		if f==0:cut(cx-size, y-size,size*2,size*2,DARK[f],size*.34)
		elif f==1:spot(cx,y,size,DARK[f])
		else:mark(cx,y,size*1.3,DARK[f])

func pocket():
	height=float(u.sheet.y)
	spread=float(u.sheet.x)
	short=u.layout=="wide"
	spine=round(spread*.5) if short else 0.0
	page=spine if short else spread
	rect(0,0,spread,height,PAPER)
	match u.dialog:
		"home":p_cover()
		"help","how":p_guide()
		"reset","early":p_ask()
		"stock":p_case(false)
		_:
			match t.mode:
				"play":p_press()
				"pick":p_reward()
				"swap":p_case(true)
				_:p_report()

func p_cover():
	var h=height if short else 341+(height-720)*.47
	var w=page
	rect(0,0,w,h,NIGHT)
	rect(14,14,w-28,h-28,"d35137")
	rect(19,19,w-38,h-38,SUN)
	rect(24,24,w-48,h-48,IVORY)
	for x in [37,w-37]:
		for y in [37,h-37]:tack(x,y,1.05,INK)
	var k=minf((w-86)/442.0,(h-124)/475.0)
	bouquet(w*.5,h*.5-13,k)
	rect(68,h-76,w-136,38,INK)
	txt(68,h-50,"FRUITS   DE   SAISON",18,PAPER,w-136)
	var a=spine+22
	var b=0 if short else h
	var span=spread-spine-44
	var top=b+(32 if short else 27+(height-720)*.19)
	crest(a,top,span)
	line(a,top+span*.205,a+span,top+span*.205,2,NIGHT)
	var start=top+span*.205
	txt(a,start+35,"Three posters. Four shifts each.",18,INK,span)
	txt(a,start+60,"Swap one block between orders.",18,INK,span)
	var y=height-(205 if short else 204+(height-720)*.19)
	txt(a,y+32,"Order book",18,INK,0,125)
	button(a+span-198,y,51,50,"minus","−",DUST,INK,24)
	txt(a+span-147,y+33,"%04d"%u.new_number,23,NIGHT,96)
	button(a+span-51,y,51,50,"plus","+",DUST,INK,24)
	button(a,y+66,span,58,"go","Start printing",LEAF,IVORY,21)
	button(a,y+136,span-149,50,"help","How to play",DUST,NIGHT,17)
	button(a+span-137,y+136,137,50,"motion","Motion "+("off" if u.quiet else "on"),DUST,NIGHT,17)

func p_header():
	txt(16,39,"%04d"%t.number,21,INK,0,76)
	var w=(page-113)/3.0
	for i in 3:
		button(79+i*(w+9),10,w,48,["stock","help","reset"][i],["Blocks","Rules","Restart"][i],DUST,NIGHT,16)
	line(16,68,page-16,68,2,NIGHT)

func p_poster(y,h):
	var w=page-32
	var k=minf((h-22)/190.0,.87)
	var cx=16+round(h*.5)+5
	cut(16,y,w,h,NIGHT)
	cut(19,y+3,w-6,h-6,IVORY,6)
	seal(cx,y+h*.5,k*(1+.07*settle()),t.job)
	var x=16+h+8
	var span=page-33-x
	txt(x,y+h*.29,"%s    %d / 3"%[Stock.JOBS[t.job].to_upper(),t.job+1],17,INK,0,span)
	txt(x,y+h*.59,"%d / %d prints"%[t.total,t.target()],22,LEAF,0,span)
	rect(x,y+h*.76,span,9,DUST)
	var n=minf(1.0,float(t.total)/t.target())
	rect(x,y+h*.76,span*n,9,LEAF)

func p_metrics(y):
	txt(16,y+24,"Shift %d / 4"%t.turn,17,INK,0,104)
	txt(132,y+24,"Ink %d / 3"%t.ink,17,INK,0,88)
	var name="None" if t.last<0 else Stock.FRUITS[t.last]
	txt(page-128,y+24,"Last  "+name,17,INK,0,115)

func p_tile(x,y,w,h,i):
	var face=t.which(i)
	if face<0:
		cut(x,y,w,h,DUST)
		cut(x+2,y+2,w-4,h-4,PAPER)
		mark(x+w*.5,y+h*.43,11,RULE)
		txt(x,y+h*.69,"Empty",16,STEM,w)
		return
	var block=Stock.PLATES[face]
	var valid=t.allowed(i)
	var selected=i==u.selected
	var hot=aim(x,y,w,h,str(i+1))
	if selected or hot:cut(x-4,y-4,w+8,h+8,SUN if hot else LEAF,10)
	cut(x,y,w,h,NIGHT)
	cut(x+2,y+2,w-4,h-4,("fff0b5" if selected else IVORY) if valid else "edddba",7)
	spot(x+21,y+22,13,LEAF if selected else NIGHT)
	txt(x+8,y+27,i+1,15,PAPER,26)
	txt(x+w-72,y+27,"%d ink"%block[2],16,INK,62)
	if selected:tick(x+w/2-4,y+21,.86,LEAF)
	var size=clampf((h-105)/151.0,.32,.85)
	# Number and cost occupy the empty space beside the crown of the fruit.
	specimen(block[1],x+w*.50,y+34+(h-105)*.58,size,-.14 if i%2 else .16)
	txt(x,y+h-48,block[0],18,INK,w)
	line(x+11,y+h-40,x+w-11,y+h-40,1,RULE)
	var gain=t.forecast(i)[1]
	var extra=block[6]
	if not valid:extra="Low ink"
	elif extra=="Return 1 ink":extra="Ink +1"
	elif extra=="Draw 1 / Ink +1":extra="Draw 1, ink +1"
	if extra=="":
		txt(x,y+h-14,"+%d prints"%gain,17,LEAF,w)
	else:
		txt(x+3,y+h-14,"+%d"%gain,17,INK if not valid else LEAF,49)
		txt(x+48,y+h-14,extra,15,INK,w-54)

func p_press():
	p_header()
	var h=97 if short else 116+round((height-720)*.15)
	p_poster(80,h)
	p_metrics(85+h)
	var y=14 if short else 127+h
	var span=spread-spine
	var w=(span-46)*.5
	var bh=height-78
	var foot=bh-77
	var depth=(height-42)*.5 if short else floor((foot-y-15)*.5)
	for i in 4:p_tile(spine+16+(i%2)*(w+14),y+floori(i/2.0)*(depth+14),w,depth,i)
	var title="Pick a block"
	var note="Change fruit for 2 extra prints."
	if u.selected>=0:
		var pred=t.forecast(u.selected)
		var name=Stock.PLATES[t.which(u.selected)][0]
		title="%s    +%d prints    %d ink"%[name,pred[1],pred[0]]
		if t.allowed(u.selected):title="%s     %d to %d prints"%[name,t.total,t.total+pred[1]]
		note="First fruit of the shift." if t.last<0 else ("Includes 2 for changing fruit." if pred[2]>0 else "Same fruit as the last print.")
		if not t.allowed(u.selected):note="Not enough ink for this block."
	elif not t.can_act():
		title="Out of ink" if t.ink==0 else "No block fits"
		note="Undo a print or end this shift." if t.turn<4 else "Undo a print or close this order."
	elif t.record.size()>0 and t.record.back()[0]==t.turn:
		var row=t.record.back()
		title="%s    +%d printed    %d left"%[Stock.PLATES[row[2]][0],row[3],t.target()-t.total]
		note="Bonuses are included on each block."
	if u.warning!="":note=u.warning
	txt(16,foot+32,title,19,NIGHT,0,page-32)
	txt(16,foot+57,note,16,INK,0,page-32)
	var width=page-32
	button(16,bh,width-219,55,"go","Print",LEAF,IVORY,19,t.allowed(u.selected))
	button(page-225,bh,82,55,"undo","Undo",DUST,INK,17,not t.undo.is_empty())
	button(page-133,bh,117,55,"end","End shift" if t.turn<4 else "Close order",INK,PAPER,17)

func p_reward():
	p_header()
	var h=103 if short else 121+round((height-720)*.21)
	p_poster(82,h)
	txt(16,h+122,Stock.JOBS[t.job]+" delivered",26,LEAF,0,page-32)
	var job=t.job+1
	txt(16,h+154,"Pick a block for the %s poster."%Stock.JOBS[job].to_lower(),18,NIGHT,0,page-31)
	var y=19 if short else h+172
	var gap=12
	var bh=height-67
	var depth=floor((height-64)/3.0) if short else floor((bh-y-80)/3.0)
	var w=spread-spine-32
	for i in 3:
		var top=y+(depth+gap)*i
		var x=spine+16
		var b=Stock.PLATES[Stock.PICK[t.job][i]]
		var hot=aim(x,top,w,depth,str(i+1))
		var sel=i==u.selected
		if hot or sel:cut(x-4,top-4,w+8,depth+8,SUN if hot else LEAF)
		cut(x,top,w,depth,INK)
		cut(x+2,top+2,w-4,depth-4,"fff0b5" if sel else IVORY,7)
		txt(x+2,top+27,i+1,15,INK,32)
		specimen(b[1],x+70,top+depth*.56,minf(.67,(depth-25)/150.0),-.17)
		txt(x+119,top+depth*.31,b[0],20,NIGHT,0,w-164)
		txt(x+119,top+depth*.31+25,"%d ink     +%d prints"%[b[2],b[3]],17,INK,0,w-132)
		txt(x+119,top+depth*.31+49,b[6],16,LEAF,0,w-132)
		if sel:tick(x+w-26,top+26,1.0,LEAF)
	var label="Next target    %d prints"%Stock.GOALS[job] if u.warning=="" else u.warning
	txt(16,bh-20,label,17,INK,0,page-33)
	button(16,bh,page-32,56,"go","Choose a block to replace",LEAF,IVORY,18,u.selected>=0)

func p_case(swap:bool):
	var y=0
	var w=(page-44)*.5
	if swap:
		p_header()
		var b=Stock.PLATES[t.picked]
		txt(16,105,"Make room for "+b[0],23,NIGHT,0,page-32)
		txt(16,133,"%d ink    +%d prints    %s"%[b[2],b[3],b[6]],16,LEAF,0,page-32)
		y=151
	else:
		txt(16,51,"Eight blocks",28,NIGHT,0,page-148)
		button(page-123,16,107,49,"close","Return",INK,PAPER,17)
		line(16,81,page-16,81,2,INK)
		txt(16,114,"Draw %d     Hand %d     Press %d    Recycle %d"%[t.bag.size(),4-t.hand.count(-1),t.work.size(),t.spent.size()],16,INK,0,page-32)
		y=136
	var h=floor((height-y-(161 if swap else 139))/4.0)
	if short:
		y=12
		h=83
		w=(spread-spine-44)*.5
	for i in 8:
		var x=spine+16+(i%2)*(w+12)
		var top=y+floori(i/2.0)*(h+11)
		var f=Stock.PLATES[t.deck[i]]
		var sel=swap and u.selected==i
		var hot=swap and aim(x,top,w,h,str(i+1))
		if sel or hot:cut(x-4,top-4,w+8,h+8,SUN if hot else LEAF)
		cut(x,top,w,h,NIGHT)
		cut(x+2,top+2,w-4,h-4,"fff0b5" if sel else IVORY,6)
		var m=roundi((h-80)*.5)
		txt(x+10,top+23+m,"%02d"%(i+1),15,INK,0,26)
		txt(x+42,top+23+m,f[0],17,NIGHT,0,w-49)
		specimen(f[1],x+24,top+53+m,.29,-.17)
		txt(x+50,top+46+m,"%d ink   +%d"%[f[2],f[3]],16,INK,0,w-57)
		var caption=t.location(i)
		if swap:caption="Replace" if sel else ("Base block" if f[6]=="" else f[6])
		txt(x+50,top+69+m,caption,15,LEAF,0,w-54)
		if sel:tick(x+w-18,top+62+m,.68,LEAF)
	var bh=height-76
	if swap:
		var hint="Choose which block to give up."
		if u.selected>=0:
			hint="%02d    %s   to   %s"%[u.selected+1,Stock.PLATES[t.deck[u.selected]][0],Stock.PLATES[t.picked][0]]
		txt(16,bh-21,hint if u.warning=="" else u.warning,18,NIGHT,0,page-32)
		button(16,bh,101,54,"back","Back",DUST,INK,17)
		button(127,bh,page-143,54,"go","Replace and play",LEAF,IVORY,18,u.selected>=0)
	else:
		if short:seal(page/2,211,.66,t.job)
		line(16,bh-13,page-16,bh-13,1,RULE)
		txt(16,bh+16,"Cards on the press and in your hand",17,INK,0,page-32)
		txt(16,bh+41,"go to the recycle pile after each shift.",17,INK,0,page-32)

func p_guide():
	txt(17,53,"How to print",31,NIGHT,0,page-36)
	line(17,76,page-17,76,2,NIGHT)
	var steps=[
		["1    Ink the block","Pick a block and press Print.","You get 3 ink per shift.","Pay before ink is returned."],
		["2    Change fruit","Switch fruit for 2 more prints.","Previews include the bonus.","Draw refills the same slot."],
		["3    Fill the order","You have 4 shifts per poster.","Trade between orders.","Finish all 3 posters to win."]
	]
	var h=round((height-292)/3.0)
	for i in 3:
		var x=0
		var y=93+i*h
		if short:
			x=spine if i>0 else 0.0
			y=[100,36,201][i]
		specimen(i,x+50,y+50,.54,-.22+i*.23)
		txt(x+96,y+19,steps[i][0],19,NIGHT,0,page-108)
		for j in 3:txt(x+96,y+51+j*23,steps[i][j+1],16,INK,0,page-106)
	var foot=height-170
	if short:foot=228
	line(16,foot,page-16,foot,1,RULE)
	txt(16,foot+31,"Undo only works in the current shift.",17,INK,0,page-32)
	txt(16,foot+58,"End shift deals a fresh hand.",17,INK,0,page-32)
	button(16,height-79,151,54,"motion","Motion "+("off" if u.quiet else "on"),DUST,INK,17)
	button(177,height-79,page-193,54,"close","Return",LEAF,PAPER,18)

func p_ask():
	var again=u.dialog=="reset"
	var final_shift=t.turn==4
	var title="Restart this book?" if again else ("Close this order?" if final_shift else "End this shift?")
	var top=0 if short else round((height-590)*.5)
	rect(0,0,spread,height,NIGHT)
	if short:
		cut(12,12,spread-24,height-24,PAPER,14)
		seal(spine*.51,198,1.51,t.job)
		top=-188
	else:
		cut(13,top,spread-26,587,PAPER,14)
		seal(page*.5,top+132,1.00,t.job)
	var x=spine+29
	var w=spread-spine-58
	txt(x,top+291,title,28,INK,w)
	line(x,top+316,x+w,top+316,2,INK)
	var copy=["The current hand will be recycled.","You still have a playable block."]
	if again:copy=["You will lose these blocks", "and all progress in this book."]
	elif final_shift:copy=["You still have a playable block.","Closing now ends this run."]
	txt(x,top+353,copy[0],17,INK,w)
	txt(x,top+378,copy[1],17,INK,w)
	var by=height-163 if short else top+424
	button(x,by,w,56,"close","Keep playing",LEAF,IVORY,18)
	button(x,by+67,w,54,"go","Restart" if again else ("Close order" if final_shift else "End shift"),DUST,NIGHT,18)

func p_report():
	var won=t.mode=="won"
	var y=height if short else round(302+(height-720)*.48)
	rect(0,0,page,y,NIGHT)
	txt(0,42,"ORDER BOOK    /    %04d"%t.number,17,PAPER,page)
	if won:
		bouquet(page*.5,y*.515,.53 if short else (y-120)/465.0,true)
	else:
		seal(page*.5,y*.52,(y-132)/208.0,t.job,true)
	txt(0,y-28,"Market day!" if won else "Out of time",33,PAPER,page)
	var x=spine+18
	var w=spread-spine-36
	var a=0 if short else y
	var info="Three posters ready for market." if won else "%s needed %d more prints."%[Stock.JOBS[t.job],t.target()-t.total]
	txt(x,a+49,info,20,INK,w)
	for i in 3:
		var top=a+79+64*i
		line(x,top,x+w,top,1,RULE)
		txt(x+3,top+39,Stock.JOBS[i],19,NIGHT)
		if i<t.report.size() or i==t.job:
			var n=t.report[i][0] if i<t.report.size() else t.total
			txt(x+100,top+39,"%d / %d"%[n,Stock.GOALS[i]],19,NIGHT,105)
			txt(x+w-90,top+39,"Ready" if i<t.report.size() else "Short",17,LEAF,87)
		else:txt(x+100,top+39,"Not started",17,INK,105)
	line(x,a+271,x+w,a+271,1,RULE)
	button(x,height-86,w*.5-6,58,"go","Retry",LEAF,IVORY,19)
	button(x+w*.5+6,height-86,w*.5-6,58,"next","Next book",DUST,NIGHT,18)


func build(control)->Array:
	ops=[]
	targets=[]
	u=control
	t=u.t
	if u.layout!="desk":
		pocket()
		u=null
		t=null
		return targets
	match u.dialog:
		"home":home()
		"help","how":guide()
		"reset","early":confirm()
		"stock":drawer(false)
		_:
			match t.mode:
				"play":desk()
				"pick":reward()
				"swap":drawer(true)
				_:finish()
	u=null
	t=null
	return targets

func crest(x,y,width,paper=PAPER):
	# Carved display type. The round counter in each P is knocked out by hand.
	var k=width/434.0
	at(x,y,k)
	for i in 7:
		var left=[0,57,96,212,270,329,388][i]
		at(x+k*left,y+k*[-1,1,0,1,-1,0,1][i],k,[-.019,.018,-.01,.009,.012,-.01,.01][i])
		match i:
			0,2,3:
				poly([0,0,32,0,46,6,52,17,51,35,43,44,32,48,22,48,22,61,29,63,29,71,0,71,0,63,5,61,5,10,0,8],NIGHT)
				poly([21,11,28,10,34,14,35,29,30,36,21,37],paper)
				stroke(10,30,9,51,1,paper)
			1:
				poly([0,0,31,0,31,9,24,11,24,60,31,62,31,71,0,71,0,62,7,60,7,11,0,9],NIGHT)
			4,5:
				poly([0,0,49,0,50,21,41,21,37,12,22,12,22,29,31,29,33,25,40,25,40,46,33,46,31,41,22,41,22,59,37,59,43,48,51,48,49,71,0,71,0,63,5,61,5,10,0,8],NIGHT)
				stroke(32,5,44,4,1,paper)
			6:
				poly([0,0,30,0,30,8,23,11,23,59,33,59,39,46,47,46,46,71,0,71,0,63,5,61,5,10,0,8],NIGHT)
	at(x+178*k,y+36*k,k,-.08)
	oval(0,0,28,29,SUN)
	# A double loop and a cross-cut at its tail.
	oval(-3,-8,12,12,NIGHT)
	oval(-3,-9,4,5,SUN)
	oval(-4,8,15,12,NIGHT)
	oval(-5,8,6,6,SUN)
	poly([-13,-3,-5,-8,18,14,15,20,10,19],NIGHT)
	poly([7,-3,22,-3,22,2,18,3,11,13,7,9,11,3,7,2],NIGHT)

func bouquet(x,y,k,dark_paper=false):
	spot(x,y,190*k,"f5c66b")
	spot(x-3*k,y+4*k,174*k,"ffdb86")
	for i in 15:
		var a=i*TAU/15+.09
		mark(x+204*k*cos(a),y+192*k*sin(a),(9+(i%3)*6)*k,(SUN if i%2 else IVORY) if dark_paper else (LEAF if i%2 else INK))
	specimen(0,x-86*k,y-24*k,2.36*k,-.41)
	specimen(1,x+96*k,y-23*k,2.09*k,.31)
	specimen(2,x+23*k,y+91*k,2.03*k,.34)

func seal(x,y,k,job,dark_paper=false):
	spot(x,y,k*85,[SUN,"ffbf78","f7be87"][job])
	for i in 10:
		var a=i*TAU/10+.13
		mark(x+k*89*cos(a),y+k*87*sin(a),(6+i%2*3)*k,IVORY if dark_paper else INK)
	specimen(job,x,y+6*k,1.12*k,-.22)

func tack(x,y,k,col):
	line(x-5*k,y,x+5*k,y,1.3*k,col)
	line(x,y-5*k,x,y+5*k,1.3*k,col)
	spot(x,y,k*2,col)


func paint(v:Node2D):
	var f=ThemeDB.fallback_font
	for g in ops:
		var p=g[1]
		match g[0]:
			"r":v.draw_rect(Rect2(p[0],p[1],p[2],p[3]),Color(g[2]))
			"l":v.draw_line(Vector2(p[0],p[1]),Vector2(g[2][0],g[2][1]),Color(g[4]),g[3],true)
			"c":v.draw_circle(Vector2(p[0],p[1]),g[2],Color(g[3]),true,-1.0,true)
			"p":
				var a=PackedVector2Array()
				for pair in p:a.append(Vector2(pair[0],pair[1]))
				v.draw_colored_polygon(a,Color(g[2]))
			"t":
				var start=Vector2(p[0],p[1])
				if g[5]>0:
					start.x+=round((g[5]-f.get_string_size(g[2],HORIZONTAL_ALIGNMENT_LEFT,-1,g[3]).x)*.5)
				v.draw_string(f,start,g[2],HORIZONTAL_ALIGNMENT_LEFT,-1,g[3],Color(g[4]))
