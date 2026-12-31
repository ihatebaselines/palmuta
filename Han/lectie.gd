extends "res://Han/ornamente.gd"

# A little practice deck, with exactly the same ranks, textures, pattern
# detector and physical controls as the main table. No campaign RNG or wallet.
const PACK=preload("res://Han/razboi.gd")
const BACK=preload("res://Tarot/00-verso.png")
const PAPER=preload("res://Han/Foaie.png")
const CREAM=Color("fff0cb")
const GOLD=Color("f7c36a")
const INK=Color("182749")
const WINE=Color("8b211b")
const ACTION=Rect2(464,535,352,55)
const CLOSE=Rect2(880,110,172,46)
const CHOICES=[Rect2(418,300,128,168),Rect2(576,300,128,168),Rect2(734,300,128,168)]
const DOSES=[12,4,9]
enum Step {FLIP,DOUBLE,WAIT,MIDDLE,SANDWICH,TAROT,CUP,DONE}
var step=0
var deck
var from_table=false
var timer=0.
var error=""
var feedback=0.
var art

func setup(game):
	h=game
	h.hud.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index=90
	mouse_filter=Control.MOUSE_FILTER_STOP
	hide()

func open(start_duel=false):
	if visible:return
	from_table=start_duel
	deck=PACK.new()
	deck.piles=[[Vector2i(6,1),Vector2i(4,0),Vector2i(4,3)],[Vector2i(6,2),Vector2i(8,1),Vector2i(3,3)]]
	deck.reset_round()
	art=load(h.R.art(10))
	show()
	advance(Step.FLIP)

func close():
	if not visible:return
	hide()
	art=null
	deck=null
	if from_table:
		h.data.tutorial=true
		h.commit()
		h.challenge()
	else:h.velvet.queue_redraw()

func advance(value):
	step=value
	timer=0.
	error=""
	feedback=0.
	queue_redraw()

func retry(msg):
	error=msg
	feedback=2.
	h.cue("Carton",-16.,.81)
	queue_redraw()

func flip():
	deck.flip()
	h.cue("carte",-9.,1.02)
	advance(step+1)

func handle(e):
	if e is InputEventMouseMotion:
		queue_redraw()
		return
	var mouse=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var key=e is InputEventKey and e.pressed and not e.echo
	if not mouse and not key:return
	if e.is_action_pressed("ui_cancel") or (mouse and CLOSE.has_point(e.position)):
		close()
		return
	var confirm=(key and e.physical_keycode in [KEY_ENTER,KEY_KP_ENTER]) or (mouse and ACTION.has_point(e.position))
	var tap=h.binds.matches(e,KEY_SPACE) or (mouse and Rect2(360,289,560,185).has_point(e.position))
	if step in [Step.FLIP,Step.WAIT,Step.MIDDLE]:
		if deck.turn==1:return
		if confirm or h.binds.matches(e,KEY_F) or (mouse and step==Step.FLIP and CHOICES[1].has_point(e.position)):
			flip()
		elif tap:retry(loc("Prea devreme! La masă, o palmă greșită îți crește alcoolemia.","Too early! A false slap raises your alcohol level."))
	elif step in [Step.DOUBLE,Step.SANDWICH]:
		if deck.can_hit and (tap or confirm):
			h.cue("palma",-9.)
			deck.award(0)
			advance(step+1)
		elif h.binds.matches(e,KEY_F):retry(loc("Acum e momentul să dai palma!","Now is the time to slap!"))
	elif step==Step.TAROT:
		if confirm or tap:
			h.cue("Descantec",-9.)
			advance(Step.CUP)
	elif step==Step.CUP:
		for i in 3:
			if (mouse and CHOICES[i].has_point(e.position)) or (key and e.physical_keycode==KEY_1+i):
				if DOSES[i]==DOSES.min():
					h.cue("Pahar",-8.)
					advance(Step.DONE)
				else:retry(loc("Caută ceașca luminată de Licurici.","Find the cup lit by the Firefly."))
				return
	elif step==Step.DONE and confirm:close()

func _process(dt):
	if not visible:return
	timer+=dt
	if step in [Step.DOUBLE,Step.MIDDLE] and deck.turn==1 and timer>.56:
		deck.flip()
		h.cue("carte",-8.,.91)
		if step==Step.MIDDLE:advance(Step.MIDDLE)
		else:queue_redraw()
	if feedback>0.:
		feedback=maxf(0.,feedback-dt)
		queue_redraw()
	if timer<.86 and h.motion==0:queue_redraw()

func center(msg,y,px,color,width=795,x=640,serif=false):
	line(msg,x-width*.5,y,width,px,color,HORIZONTAL_ALIGNMENT_CENTER,serif)

func cup(i):
	var r=CHOICES[i]
	var p=r.get_center()+Vector2(0,3)
	var lit=i==DOSES.find(DOSES.min())
	var hover=r.has_point(get_local_mouse_position())
	if lit:
		for j in 9:draw_circle(p,55+j*4,Color(.91,1.,.33,.047))
	box(r,Color("214438cc") if lit else Color("100d0b77"),CREAM if hover else GOLD if lit else Color("7d6240"))
	draw_arc(p+Vector2(30,0),18,-PI*.58,PI*.58,32,CREAM,7.,true)
	draw_colored_polygon([p+Vector2(-38,-21),p+Vector2(38,-21),p+Vector2(22,28),p+Vector2(-22,28)],CREAM)
	draw_line(p+Vector2(-24,30),p+Vector2(24,30),GOLD,5.)
	draw_set_transform(p-Vector2(0,21),0.,Vector2(1.,.31))
	draw_circle(Vector2.ZERO,38.,GOLD)
	draw_circle(Vector2.ZERO,34.,Color("733217"))
	draw_set_transform(Vector2.ZERO)
	for k in range(-1,2):crest(p+Vector2(17*k,3),8,WINE)
	center(str(i+1),r.position.y+26,18,CREAM,100,p.x,true)
	center("+4" if lit else "?",r.end.y-14,22,GOLD,100,p.x,true)

func _draw():
	if not visible:return
	draw_rect(Rect2(Vector2.ZERO,size),Color("0c0806be"))
	box(Rect2(210,98,860,527),Color("11332d"),GOLD,17)
	box(Rect2(220,108,840,507),Color("092420"),Color("977740"),12)
	var part=1 if step<=Step.DOUBLE else 2 if step<=Step.SANDWICH else 3 if step==Step.TAROT else 4
	for i in 4:crest(Vector2(257+i*24,136),9,GOLD if i<part else Color("6b6b46"))
	center(loc("LECȚIE LA MASĂ","TABLE LESSON")+"   ◆   %d / 4"%part,143,16,GOLD,376,640,true)
	center(loc("Sari","Skip")+"   ·   Esc" if from_table else loc("Înapoi","Back")+"   ·   Esc",143,16,CREAM,160,CLOSE.get_center().x)
	var flip_key=h.binds.text(KEY_F)
	var slap_key=h.binds.text(KEY_SPACE)
	var title=""
	var body=""
	var button=loc("Întoarce o carte","Flip a card")+"   ·   "+flip_key
	var hint=loc("La masă joci pe rând cu adversarul.","At the table you take turns with your rival.")
	match step:
		Step.FLIP:
			title=loc("Prima mână","Your first hand")
			body=loc("Tu începi. Întoarce o carte și așteaptă răspunsul lui Matei.","You go first. Flip a card and wait for Matei to answer.")
		Step.DOUBLE,Step.SANDWICH:
			title=loc("Pereche","Pair") if step==Step.DOUBLE else loc("Sandviș","Sandwich")
			if not deck.can_hit:
				body=loc("Matei întoarce o carte…","Matei is playing…")
				button=""
			else:
				body=loc("Două cărți de aceeași valoare. Dă palma înaintea lui Matei!","Two cards of equal rank. Slap before Matei!") if step==Step.DOUBLE else loc("Cinci, nouă, cinci. Prima și ultima se potrivesc. Dă palma!","Five, nine, five. The outside cards match. Slap!")
				button=loc("Dă palma","Slap")+"   ·   "+slap_key
			hint=loc("Poți și să apeși pe cărțile din mijloc.","You can also click the cards in the middle.")
		Step.WAIT,Step.MIDDLE:
			title=loc("Urmărește trei cărți","Watch three cards")
			body=loc("Începem o mână nouă. Întoarce prima carte.","New hand. Flip the first card.") if step==Step.WAIT else loc("Cinci și nouă. Nu da palma. Mai întoarce o carte.","Five and nine. Don't slap. Flip one more card.")
			if deck.turn==1:
				body=loc("Așteaptă să joace Matei…","Wait for Matei…")
				button=""
			hint=loc("Un as, valet, damă sau rege cere 1, 2, 3 sau 4 răspunsuri.","An ace, jack, queen or king calls for 1, 2, 3 or 4 replies.")
		Step.TAROT:
			title=loc("Ai câștigat mâna!","You won the hand!")
			body=loc("Înainte să alegi o ceașcă poți juca tarot. Încearcă Licuriciul.","You may play tarot before choosing a cup. Try the Firefly.")
			hint=loc("Licuriciul îți arată cea mai slabă băutură.","The Firefly reveals the weakest drink.")
			button=loc("Joacă Licuriciul","Play Firefly")+"   ·   Enter"
		Step.CUP:
			title=loc("Alege ceașca","Choose your cup")
			body=loc("Ține alcoolemia sub limită. Alege băutura cu doar 4 puncte.","Stay below your limit. Choose the drink worth just 4 points.")
			button=""
			hint=loc("Apasă pe o ceașcă sau folosește tastele 1, 2, 3.","Click a cup or use keys 1, 2, 3.")
		Step.DONE:
			title=loc("Ești gata de duel","Ready to play")
			body=loc("Ai ales +4. Dacă rivalul ajunge primul la limită, câștigi duelul.","You chose +4. Win by making your rival reach the limit first.")
			hint=loc("Poți repeta lecția oricând din jurnal.","You can replay this lesson from your journal.")
			button=loc("Joc cu Matei","Play Matei") if from_table else loc("Înapoi la jurnal","Back to journal")
			button+="   ·   Enter"
	center(title,215,34,CREAM,760,640,true)
	center(body,257,20,CREAM)
	if step<=Step.SANDWICH:
		var n=deck.center.size()
		for j in maxi(1,n):
			var card=BACK if not n else h.stacks[deck.center[j].x][deck.center[j].y]
			var at=Vector2(640+143*(j-(n-1)*.5) if n else 640.,383.)
			if j==n-1 and h.motion==0:at.y-=22.*(1.-smoothstep(0.,.22,timer))
			var rect=Rect2(at-Vector2(58,85),Vector2(116,170))
			if deck.can_hit and j in [0,n-1]:box(rect.grow(5),GOLD,CREAM)
			draw_texture_rect(card,rect,false)
	elif step==Step.TAROT:draw_texture_rect(art,Rect2(576,286,128,190),false)
	elif step==Step.CUP:
		for i in 3:cup(i)
	else:
		draw_texture_rect_region(PAPER,Rect2(346,310,588,139),Rect2(234,216,590,141))
		center(loc("100 XP   ◆   un nivel","100 XP   ◆   one level"),351,23,WINE,534,640,true)
		center(loc("O carte îmbunătățită îți aduce 50 XP.","Each card upgrade earns 50 XP."),387,18,INK)
		center(loc("La nivelul 5, o carte de rang III poate evolua la IV.","At level 5, a rank III card can evolve to IV."),419,18,INK)
	center(error if feedback>0. else hint,509,17,Color("ffb38a") if feedback>0. else GOLD)
	if button!="":
		box(ACTION,Color("aa3220") if ACTION.has_point(get_local_mouse_position()) else WINE,GOLD)
		center(button,570,21,CREAM,324,640,true)
