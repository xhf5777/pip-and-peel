extends RefCounted

# [name, family, ink, impression, fills the empty slot, returned ink, description]
const PLATES=[
	["Pear",0,1,3,false,0,""],
	["Plum",1,1,2,true,0,"Draw 1"],
	["Fig",2,2,7,false,0,""],
	["Russet",0,1,6,true,0,"Draw 1"],
	["Prune",1,0,3,false,0,"Free"],
	["Tiger fig",2,2,10,false,1,"Return 1 ink"],
	["Comice",0,1,8,false,1,"Return 1 ink"],
	["Mirabelle",1,1,8,true,0,"Draw 1"],
	["Honey fig",2,2,15,true,1,"Draw 1 / Ink +1"]
]
const START=[0,1,2,0,1,2,0,1]
const FRUITS=["Pear","Plum","Fig"]
const JOBS=["Pears","Plums","Figs"]
const GOALS=[34,45,56]
const LIMIT=4
const CAP=3
const REF=412
const PICK=[[3,4,5],[6,7,8]]
static func ordered(job:int,number:int)->Array:
	# Defined arithmetic, no dependence on Godot RNG state.
	var pile=range(START.size())
	var s=(number*773+job*101+19)%65521
	for i in range(pile.size()-1,0,-1):
		s=(s*173+41)%65521
		var j=s%(i+1)
		var p=pile[i]
		pile[i]=pile[j]
		pile[j]=p
	return [pile,s]

