extends SceneTree
# Only send actual key presses and pointer clicks to the loaded game.
# Never read hidden cup values, the opponent's planned reaction or the next card.
var game
var trial=137
var delay=.54
var elapsed=0.
var actions=0
var next=0.
var last_serial=""
var rng=RandomNumberGenerator.new()
var used=0
var successful=0
var actions_at=0
var slaps=0
var day=0
var started=0.
var rounds=0
var cup_n=0
var miss=0
var shown=0
var wins=0
var playing=false
var output=""
var shot_ids={}
var strikes=0
var thinking=""
var intended=""
var selected_cup=-1
var brain="normal"
var slow=false
var visible_hand=[]
var click_point=Vector2.ZERO
var last_hand=0
var turn_tag=""
var exposed=0
var peeked=false
var auto_start=true
var clicks=0
var done=false
var active=true
var fixture=-1
var got=0
var losses=0
var alternating=false
var initial_opponent=""
var logged=0
var replacements=0
var last_seen_hand=0
var interval=0.
var frame_num=0
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func go():
	var args=OS.get_cmdline_user_args()
	if args.size()>0:trial=int(args[0])
	if args.size()>1:delay=float(args[1])
	if args.size()>2:brain=args[2]
	if args.size()>3:output=args[3]
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await create_timer(.76).timeout
	rng.seed=trial+909
	seed(trial)
	if args.size()>4 and int(args[4])>=0:
		# Optional isolated comparison only. Full playthroughs start fresh and never use this.
		fixture=int(args[4])
		game.data.day=fixture
		game.data.streak=fixture
		game.data.wins=fixture
		game.data.level=1+fixture
		game.data.hard=brain=="hard"
	print("RUN ",trial," ",delay," ",brain)
	started=elapsed
	press(game.menu.get_node("Rapid"))
	next=elapsed+.9
	set_auto_accept_quit(false)
	while not done:
		await process_frame
		elapsed+=root.get_process_delta_time()
		frame_num+=1
		if elapsed>=next:decide()
		if elapsed>1800 or actions>1900 or elapsed-actions_at>13.:
			print("FAIL stuck ",game.mode," ",game.phase," ",headline()," ",int(elapsed)," last ",last_serial," ",click_point)
			if output!="":await snap("stuck")
			active=false
			break
	await create_timer(4.29 if game.data.lost else .48).timeout
	game.queue_free()
	await create_timer(.36).timeout
	quit(0 if active else 1)

func snap(tag):
	if output=="" or shot_ids.has(tag):return
	shot_ids[tag]=true
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://Preview/Balans/"+output+"-"+tag+".jpg",.92)
func action(pause,serial):
	next=elapsed+pause
	actions+=1
	actions_at=elapsed
	last_serial=serial
func press(b,offset=Vector2(.5,.5)):
	if not b.is_visible_in_tree() or b.disabled:
		print("FAIL button ",b.name," ",headline())
		active=false
		done=true
		return
	click_point=b.get_global_transform()*(b.size*offset)
	var m=InputEventMouseMotion.new()
	m.position=click_point
	m.global_position=click_point
	root.push_input(m,true)
	for down in [true,false]:
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=click_point
		e.global_position=click_point
		e.pressed=down
		root.push_input(e,true)
	clicks+=1
	action(.42,b.name)
func key(code):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.physical_keycode=code
		e.keycode=code
		e.pressed=down
		root.push_input(e,true)
	action(.04,OS.get_keycode_string(code))
func choices():
	var opts=[]
	for b in (game.theatre.get_node("Aleg").get_children() if game.theatre.visible else (game.table_fx.offer_choices if game.table_fx.showing_offer else game.buttons)):
		if b.is_visible_in_tree():opts.append(b)
	return opts
func choose(option):
	for b in choices():
		if (b.text.begins_with(option) or b.accessibility_name.begins_with(option)) and not b.disabled:
			press(b)
			return true
	return false
func headline():
	return game.theatre.get_node("Cine").text if game.theatre.visible else game.column.get_node("Titlu").text
func exposed_ranks():
	var ranks=[]
	for c in game.cards_in_play:
		if c.is_visible_in_tree():ranks.append(c.texture.resource_path.get_file().get_basename().get_slice("-",1))
	return ranks
func play_cards():
	var now=game.cards.get_node("Pista/Regula").text
	var ranks=exposed_ranks()
	var serial=now+str(ranks)
	if serial!=thinking:
		var recent=ranks.duplicate()
		var hit=false
		if recent.size()>1:
			var end_rank=recent.pop_back()
			hit=end_rank==recent[-1] or (recent.size()==2 and end_rank==recent[0] and not game.no_sandwich)
		var mine="RÂNDUL TĂU" in now or "TU   ·" in now
		thinking=serial
		intended=""
		if hit and rng.randf()>.046:
			intended="hit"
			next=elapsed+clampf(rng.randfn(delay,.105),.27,1.18)
		elif mine:
			next=elapsed+rng.randf_range(.36,.64)
			intended="deal"
		if hit:shown+=1
		return
	if intended=="hit":
		strikes+=1
		key(KEY_SPACE)
	elif intended=="deal":key(KEY_F)
	intended=""
func visible_cups():
	var scores={}
	for i in game.picks.get_child_count():
		var b=game.picks.get_child(i)
		if not b.is_visible_in_tree() or b.disabled:continue
		var line=b.text.get_slice("\n",0)
		var tag=line.get_slice("·",1).strip_edges() if "·" in line else "?"
		scores[i]=5.6 if tag=="?" else (0. if tag=="Scut" else float(tag.replace("−","-")))
	return scores
func pick(aim):
	var scores=visible_cups()
	var best=-1
	var least=99999.
	for i in scores:
		var v=scores[i]
		var cost=0.
		if aim:cost=0. if v==5.6 else 3.
		else:cost=v
		cost+=rng.randf()*.04
		if cost<least:
			least=cost
			best=i
	if best<0:return
	if aim:peeked=true
	else:
		selected_cup=best
		if last_seen_hand!=rounds:
			last_seen_hand=rounds
			if game.last_win:got+=1
			else:losses+=1
	key(KEY_1+best)
	next=elapsed+.43
func hand_ids():
	var ids=[]
	for b in game.leaves.get_children():
		if b.is_visible_in_tree():ids.append(game.R.ART.find(b.texture_normal.resource_path.get_file().get_basename()))
	return ids
func score(id):
	if game.me<game.needs(id):return -1
	match id:
		0,3,19:
			if game.Tarot.reason(game,id,true)!="":return -1
			var rank=game.rank_of(id)
			var net=mini(game.me,game.Book.healing(id,rank))-game.Book.penalty(id,rank)
			return net if game.me>=game.own_cap*.6 else -1
		1,2,10,14,15:return (7 if brain=="smart" else 9) if not peeked else -1
		11,7,12:return 8
		13,9,20,21:return 11
		16:return 7 if game.me>game.rival+15 else -1
		17,18:return 2
	return -1
func tarot():
	if game.selected>=0:
		if output and not shot_ids.has("carte"):
			snap("carte")
			next=elapsed+.12
			return
		if choose("Joacă această carte") or choose("Alege ținta"):
			used+=1
			snap("carte")
			next=elapsed+.68
		else:
			key(KEY_ESCAPE)
			next=elapsed+.57
			peeked=true
			turn_tag="done"
		return
	var ids=hand_ids()
	var which=-1
	var value=0
	for i in ids.size():
		if score(ids[i])>value:
			which=i
			value=score(ids[i])
	if which<0 or turn_tag=="done" or brain=="blind":
		choose("Continuă")
		return
	press(game.leaves.get_child(which),Vector2(.45,.4))
	next=elapsed+.39
func discard():
	if game.selected>=0:
		if choose("Fac schimbul"):replacements+=1
		return
	var current=hand_ids()
	var worst=0
	for i in current.size():
		if score(current[i])<score(current[worst]):worst=i
	# 'earned' is the exposed card on the exchange prompt.
	if score(game.earned)>score(current[worst]) and brain!="blind":
		press(game.leaves.get_child(worst),Vector2(.44,.49))
		next=elapsed+.42
	else:choose("Vând cartea")
func decide():
	if game.mode=="slap":
		if game.split_time>1.0:snap("split"+str(day+1))
		if game.duel_no!=last_hand:
			last_hand=game.duel_no
			rounds+=1
			peeked=false
			turn_tag=""
			selected_cup=-1
			thinking=""
			actions_at=elapsed
		if (intended=="hit" or intended=="deal") and game.cards_in_play[2].visible and output and not shot_ids.has("ziua"+str(day+1)):
			snap("ziua"+str(day+1))
			next=elapsed+.02
			return
		play_cards()
		return
	if game.mode=="resolution" and game.cards.visible and game.table_fx.impact_type=="slap" and game.t-game.table_fx.strike_time>.20:snap("palma"+str(day+1))
	if game.mode=="result":
		if playing:
			print("DUEL ",game.opponent," ",rounds," hands | ",strikes," slaps | ",shown," seen | ",used," tarot | ",int(elapsed-started),"s | ",game.data.day," | ",game.data.coins," lei | capacity ",game.resistance())
			print("RESULT ",trial," ",day+1," ",int(not game.data.lost)," ",rounds," ",got," ",losses," ",used," ",int(elapsed-started)," ",game.resistance()," ",replacements)
			playing=false
			if fixture>=0:done=true
			if game.data.lost:
				print("END lost day ",day+1)
				done=true
		return
	if game.mode=="walk":
		if game.data.rest and game.target.begins_with("Pat"):
			key(KEY_E)
			next=elapsed+.42
		elif game.data.day>=game.ORDER.size():
			print("END clear ",int(elapsed),"s ",clicks," clicks")
			done=true
		else:
			key(KEY_ESCAPE)
			next=elapsed+.43
		return
	if game.mode=="dialog":
		if game.phase=="overflow" and elapsed-actions_at<1.17:return
		var title=headline()
		if title=="Jurnalul tău":
			if not choose("La masa de joc"):choose("La camera 1")
			next=elapsed+.84
		elif title=="Camera 1":
			choose("Dorm până dimineață")
			print("REST ",day+1)
			next=elapsed+1.79
		elif game.theatre.visible:
			day=game.data.day
			print("DAY ",day+1," ",title)
			rounds=0
			got=0
			losses=0
			replacements=0
			last_seen_hand=0
			used=0
			shown=0
			strikes=0
			last_hand=0
			started=elapsed
			playing=true
			choose("Încep provocarea")
			next=elapsed+.73
		elif game.phase=="offer":
			if output and not shot_ids.has("oferta"+str(day+1)):
				snap("oferta"+str(day+1))
				next=elapsed+.16
				return
			press(game.table_fx.offer_choices[0])
		elif game.phase=="hand":
			tarot()
		elif game.phase=="drink_check":
			choose("Beau din")
		elif game.phase=="overflow":
			discard()
		elif title.begins_with("Mâna "):
			print("HAND ",day+1," ",rounds," ",game.me,"/",game.own_cap," ",game.rival,"/",game.cap," #",selected_cup+1," ",game.R.TESTS[game.challenge_id]," ",game.ui.get_node("Replici").text.left(54))
			choose("Continuă")
			next=elapsed+.55
		elif title=="Ai câștigat!":
			if output and not shot_ids.has("victorie"+str(day+1)):
				snap("victorie"+str(day+1))
				next=elapsed+.16
				return
			choose("Înapoi în han")
			next=elapsed+.75
		return
	if game.mode=="aim" or game.mode=="pour":
		if game.mode=="pour" and last_seen_hand!=rounds and not game.last_win and game.picks.visible and elapsed-actions_at<.5:return
		pick(game.mode=="aim")