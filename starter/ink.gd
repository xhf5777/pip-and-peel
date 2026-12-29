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
		cut(x,y,w,h,DUST,6)
		txt(x,y+0.5*h+sz*0.34,s,sz,STEM,w)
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


func first_impression(control)->Array:
	u=control
	ops=[]
	targets=[]
	var order=Stock.ordered(0,u.id)[0]
	var desk=u.layout=="desk"
	var wide=u.layout=="wide"
	var w=u.sheet.x
	var h=u.sheet.y
	var page=w if not wide else w*.5
	var pad=60 if desk else 17
	var width=436 if desk else page-2*pad
	rect(0,0,w,h,PAPER)
	crest(pad,58 if desk else 30,width)
	if not desk and not wide:
		txt(pad,151,"Block proof",26,INK,0,213)
		txt(page-166,148,"First hand",18,LEAF,142)
	if desk:
		txt(567,119,"Block proof",36,NIGHT,0,311)
		line(60,193,w-60,193,2,INK)
	if wide:
		txt(pad,174,"Block proof",27,INK,0,203)
		line(pad,125,page-pad,125,2,INK)
	var x=w-336 if desk else pad
	var y=74 if desk else (200 if wide else 171)
	var a=273 if desk else width
	button(x,y,58,56,"minus","−",DUST,INK,25)
	txt(x+58,y+36,"%04d"%u.id,23,NIGHT,a-116)
	button(x+a-58,y,58,56,"plus","+",DUST,INK,25)
	var margin=60 if desk else pad
	var gutter=24 if desk else 14
	var cw=(w-2*margin-3*gutter)/4.0 if desk else (page-2*margin-gutter)*.5
	var ch=362 if desk else (173 if wide else floorf((h-358)/2.0))
	for i in 4:
		var left=margin+(cw+gutter)*i if desk else (page if wide else 0)+pad+(cw+gutter)*(i%2)
		var top=242 if desk else (15 if wide else 251)+floori(i/2.0)*(ch+gutter)
		var p=Stock.PLATES[Stock.START[order[i]]]
		var hot=aim(left,top,cw,ch,str(i+1))
		var sel=i==u.chosen
		if hot or sel:cut(left-5,top-5,cw+10,ch+10,SUN if hot else LEAF)
		cut(left,top,cw,ch,NIGHT)
		cut(left+3,top+3,cw-6,ch-6,"fff0b5" if sel else IVORY)
		spot(left+24,top+24,14,INK)
		txt(left+10,top+29,i+1,16,IVORY,28)
		specimen(p[1],left+cw/2,top+ch*.42,minf(1.36,(ch-89)/169.0),-.15+i*.08)
		txt(left,top+ch-(81 if desk else 42),p[0],27 if desk else 19,INK,cw)
		txt(left,top+ch-(38 if desk else 16),"%d ink   +%d prints"%[p[2],p[3]],20 if desk else 16,LEAF,cw)
	var label="Select an opening block." if u.chosen<0 else "Selected  %d    %s"%[u.chosen+1,Stock.PLATES[Stock.START[order[u.chosen]]][0]]
	txt(pad,h-(118 if desk else 53),label,25 if desk else 19,INK,0,535 if desk else width)
	txt(pad,h-(75 if desk else 25),"1 to 4 select. Arrows change the order book. This proof spends no ink." if desk else "Change books to see another hand.",20 if desk else 16,INK,0,1120 if desk else width)
	u=null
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

func bouquet(x,y,k):
	spot(x,y,190*k,"f5c66b")
	spot(x-3*k,y+4*k,174*k,"ffdb86")
	for i in 15:
		var a=i*TAU/15+.09
		mark(x+204*k*cos(a),y+192*k*sin(a),(9+(i%3)*6)*k,LEAF if i%2 else INK)
	specimen(0,x-86*k,y-24*k,2.36*k,-.41)
	specimen(1,x+96*k,y-23*k,2.09*k,.31)
	specimen(2,x+23*k,y+91*k,2.03*k,.34)

func seal(x,y,k,job):
	spot(x,y,k*85,[SUN,"ffbf78","f7be87"][job])
	for i in 10:
		var a=i*TAU/10+.13
		mark(x+k*89*cos(a),y+k*87*sin(a),(6+i%2*3)*k,INK)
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
