extends RefCounted

# The original seat IDs remain the keys for dialogue, save data and duel logic.
const BOOKS=[
	preload("res://Han/Gesturi/Oaspeti.png"),
	preload("res://Han/Gesturi/Cartofori.png"),
	preload("res://Han/Gesturi/Chei.png")]
const CAST=[[0,0],[1,2],[1,0],[1,1],[2,1],[2,0],[0,1],[0,2]]
const REACH=preload("res://Han/Gesturi/PeMuchie.png")
# Trims measured at the fingertips, not the waistline.
const REACH_CELLS=[
	[3,1,415,432],[837,429,1253,826],[2,432,415,825],[418,429,832,829],
	[417,838,830,1247],[2,829,415,1248],[418,4,833,426],[837,5,1253,429]]
const KEY=preload("res://Han/Gesturi/Temnicer.png")
const COUNTER=preload("res://Han/Gesturi/PurcarBar.png")

# The separate strips have different densities. Attach sizes to their frames,
# leaving the seat, its hit target and the camera's eye line in world units.
static func crop(sheet,x0,y0,x1,y1,span):
	var tex=AtlasTexture.new()
	tex.atlas=sheet
	tex.region=Rect2(x0,y0,x1-x0,y1-y0)
	tex.filter_clip=true
	tex.set_meta("zoom",float(span)/(y1-y0))
	return tex

static func fit(ch,anchor):
	if not ch.sprite_frames.has_animation(ch.animation):return
	if ch.frame>=ch.sprite_frames.get_frame_count(ch.animation):return
	var tex=ch.sprite_frames.get_frame_texture(ch.animation,ch.frame)
	var zoom=tex.get_meta("zoom",1.) if tex else 1.
	ch.scale=Vector3.ONE*zoom
	if anchor:ch.offset.y=248./zoom

static func track(ch,anchor=false):
	var update=fit.bind(ch,anchor)
	ch.animation_changed.connect(update)
	ch.frame_changed.connect(update)
	ch.sprite_frames_changed.connect(update)
	update.call()

static func clip(book,key,frames):
	book.add_animation(key)
	book.set_animation_loop(key,false)
	book.set_animation_speed(key,10.)
	for part in frames:book.add_frame(key,part[0],part[1])

static func new_keykeeper(book):
	# Reuse the timing of the existing dialogue, blink, strike and key clips.
	var images=[]
	for row in 4:
		for col in 3:
			images.append(crop(KEY,362*col+2,362*row+1,362*(col+1)-2,362*(row+1)-3,500))
	var slots={}
	for pair in [["asteptare",0,0],["asteptare",1,1],["vorba",1,2],["ras",1,3],["nervi",1,4],["gest",1,5],["palma",0,6],["palma",1,7],["palma",2,8],["ceasca",0,9],["ceasca",1,10],["ametit",1,11]]:
		slots[book.get_frame_texture(pair[0],pair[1])]=images[pair[2]]
	for key in book.get_animation_names():
		for i in book.get_frame_count(key):
			var old=book.get_frame_texture(key,i)
			if old in slots:book.set_frame(key,i,slots[old],book.get_frame_duration(key,i))

static func bar_clips(book):
	var shots=[]
	var edges=[0,395,781,1199]
	for row in 3:
		for col in 3:
			shots.append(crop(COUNTER,437*col+3,edges[row]+1,437*(col+1)-3,edges[row+1]-2,488))
	var rest=book.get_frame_texture("asteptare",0)
	clip(book,"lustru",[ [shots[0],3.4],[shots[1],1.9],[shots[0],1.8],[shots[1],1.7],[shots[0],1.9],[shots[1],1.7],[shots[2],6.1],[shots[0],2.2],[rest,1.] ])
	clip(book,"toarna",[ [shots[3],3.4],[shots[4],8.3],[shots[3],2.1],[shots[5],6.2],[rest,1.] ])
	clip(book,"carpa",[ [shots[6],2.8],[shots[7],1.8],[shots[8],3.],[shots[7],1.8],[shots[6],2.9],[shots[7],1.8],[shots[8],3.],[shots[7],2.1],[rest,1.] ])

# Same six cells and timings as Mocan.tres. Use private AtlasTextures so
# changing slots never changes the original sheet or the race flashback.
static func living_mocan(source):
	var book=source.duplicate()
	var cells={}
	for action in book.get_animation_names():
		for i in book.get_frame_count(action):
			var old=book.get_frame_texture(action,i)
			if not cells.has(old):
				var tex=old.duplicate()
				tex.atlas=preload("res://Distributie/Mocan-Viu.png")
				cells[old]=tex
			book.set_frame(action,i,cells[old],book.get_frame_duration(action,i))
	return build(7,book,true)

static func build(id,source,living=false):
	var book=source.duplicate()
	if id==5:new_keykeeper(book)
	if id==4:bar_clips(book)
	var sheet=BOOKS[CAST[id][0]]
	var x=CAST[id][1]*418
	var glance=crop(sheet,x+3,1,x+415,415,497)
	var wipe=crop(sheet,x+3,420,x+415,830,497)
	var cheers=crop(sheet,x+3,837,x+415,1252,499)
	var idle=book.get_frame_texture("asteptare",0)
	var blink=book.get_frame_texture("asteptare",1)
	var smile=book.get_frame_texture("ras",1)
	var ready=book.get_frame_texture("palma",0)
	var high=book.get_frame_texture("palma",1)
	var box=REACH_CELLS[id]
	var reach=crop(REACH,box[0],box[1],box[2],box[3],496)
	reach.set_meta("extended",true)
	if id==6:ready=crop(REACH,832,835,1253,1240,495)
	if living:
		# The shared gesture sheets already show the river marks.
		glance=idle
		wipe=blink
		cheers=book.get_frame_texture("ceasca",1)
		reach=book.get_frame_texture("palma",2)
	var mark=book.get_frame_texture("gest",1)
	var fist=book.get_frame_texture("nervi",1)
	if id==0:
		# Nicu keeps the painted expressions and cup from Nicul0/Nicul1.
		wipe=book.get_frame_texture("ametit",1)
		cheers=book.get_frame_texture("ceasca",0)
	clip(book,"pandeste",[[glance,6.1],[blink,.74],[glance,2.4],[idle,.8]])
	clip(book,"frunte",[[glance,1.8],[wipe,5.6],[blink,1.],[idle,1.]])
	clip(book,"noroc",[[idle,1.],[cheers,7.],[smile,3.],[idle,1.]])
	clip(book,"fenta",[[ready,.72],[reach,4.23],[glance,.81],[smile,1.64],[idle,.56]])
	clip(book,"scapare",[[glance,.55],[reach,3.54],[blink,.68],[glance,.93],[idle,1.]])
	clip(book,"naluca",[[smile if id in [0,2,4,6] else fist,1.75],[blink,.61],[idle,.56]])
	# Character-specific ending beats. The last pose holds until the table clears.
	var finales=[
		[[fist,3.1],[ready,1.4],[high,1.7],[reach,2.7],[high,1.4],[reach,3.8],[smile,2.2]],
		[[glance,2.],[blink,.7],[mark,7.2],[smile,6.]],
		[[ready,1.6],[high,2.1],[smile,1.6],[mark,10.]],
		[[glance,2.5],[book.get_frame_texture("tarot",2) if id==3 else mark,3.7],[mark,9.]],
		[[cheers,3.1],[book.get_frame_texture("ceasca",1),4.],[mark,8.]],
		[[blink,1.],[fist,2.3],[mark,9.],[blink,1.],[mark,3.]],
		[[cheers,3.],[book.get_frame_texture("ceasca",1),4.2],[reach,2.3],[smile,6.]],
		[[idle,2.],[glance,2.2],[reach,3.],[idle,1.1],[reach,3.6],[smile,4.4]]
	]
	clip(book,"inchidere",finales[id])
	return book
