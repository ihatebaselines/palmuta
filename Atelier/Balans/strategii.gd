extends SceneTree
# Paired replays of public events. Each deal is independent so a bad slap in one
# policy cannot change the cards served to another policy on the next hand.
const Mind=preload("res://Han/AI/jucator.gd")
const Memory=preload("res://Han/AI/memorie.gd")
const Deck=preload("res://Han/razboi.gd")
const NAMES=["Nicu","Robi","Matei","Bora","Purcar","Petruț","Cipri","Mocan"]
const STYLES=["Rapid","Atent","Prudent","Variabil","Schimbător"]
const LIVE=[Memory.SPEED,Memory.BAIT,Memory.KEEP,Memory.REST]
var total=0
var errors=0

func traces(key,series):
	var pack=[]
	for who in 8:
		for hard in 2:
			var group=[]
			for block in series:
				var p=RandomNumberGenerator.new()
				var ai=Mind.new()
				var w=Deck.new()
				var games=[]
				for j in 10:
					var num=key+block*1057+j*11
					p.seed=num
					w.leader=j%2
					w.shuffle_all(p)
					ai.setup(who,num+310,12*(j%7),hard==1)
					var turns=[]
					for i in 52:
						var side=w.turn
						var card=w.flip()
						if card==null:break
						var d=ai.observe(side,card,w.pattern,w.patterns,false)
						turns.append([w.pattern,d[0],maxf(d[2],.365 if hard else (.425 if who==3 else .455)),d[3],w.due,d[1],p.randf(),p.randf(),side])
						if w.can_hit or w.due>=0 or d[1]:break
					games.append(turns)
				group.append(games)
			pack.append(group)
	return pack

func play(trials,who,style,config,seed_key):
	var bot=Memory.new()
	var book={}
	var wins=0
	var opens=0
	var fakes=0
	var elapsed=0.
	bot.coeff_speed=config[0]
	bot.coeff_bait=config[1]
	bot.keep=config[2]
	bot.cooldown=config[3]
	for block in trials.size():
		var now=0.
		var score=0
		bot.start(book,who,seed_key+block*431+who*11)
		for turns in trials[block]:
			total+=1
			var winner=0
			var number=0
			for turn in turns:
				number+=1
				var jitter=turn[6]
				var reaction=[.27+.12*jitter,.27+.12*jitter,.53+.21*jitter,.32+.43*jitter,(.30 if block%2 else .56)+.14*jitter][style]
				if turn[0]!=0:
					if turn[1] and turn[2]<=reaction:winner=1
					else:bot.press(now+reaction,reaction,true,turn[0])
					now+=reaction
					break
				if turn[4]>=0 or turn[5]:
					winner=maxi(0,turn[4])
					break
				var beat=turn[3] if turn[8]==0 else .53
				if turn[8]==0:beat=clampf(beat+bot.rhythm(),.43,.97)
				if bot.attempt(now,number>=2):
					if turn[7]<[.23,.015,.015,.075,.05][style]:
						bot.press(now+.28,.28,false,0)
						winner=1
						break
					bot.close_window(now+beat)
				now+=beat
			score+=winner
			bot.sample.hands+=1.
			now+=5.
		bot.finish(book,score<5,block)
		wins+=score
		opens+=bot.openings
		fakes+=bot.fakes
		elapsed+=now
	return Vector3(float(wins)/(trials.size()*10.),float(fakes)/maxi(1,opens),60.*fakes/elapsed)

func control(pack,key):
	var data=[]
	for i in pack.size():
		for style in STYLES.size():
			# Fixed temperament with identical dealt events and synthetic players.
			data.append(play(pack[i],i>>1,style,[0.,0.,.8,6.],key))
	return data

func measure(pack,key,config,base,detail=false):
	var loss=0.
	var changes=0.
	var peak=0.
	var gap=0.
	var per_minute=0.
	var rows=[]
	for i in pack.size():
		var rate=[]
		for style in STYLES.size():
			var r=play(pack[i],i>>1,style,config,key)
			rate.append(r.y)
			var other=base[5*i+style]
			var delta=absf(r.x-other.x)
			changes+=delta
			peak=maxf(peak,delta)
			per_minute+=r.z
			if detail:rows.append([NAMES[i>>1],i%2,STYLES[style],other.x,r.x,r.y,r.z])
		var difference=rate[1]-rate[2]
		gap+=difference
		loss+=absf(difference-.12)
	var n=float(base.size())
	return {"policy":config,"loss":loss/pack.size()+2.*changes/n,"gap":gap/pack.size(),"mean_change":changes/n,"worst":peak,"per_min":per_minute/n,"rows":rows}

func _init():
	var train=traces(8131,12)
	var ref=control(train,8131)
	var board=[]
	for fast in [.12,.18,.24,.30]:
		for bait in [.08,.12,.16]:
			for decay in [.60,.80,.95]:
				for gap in [6.,8.,10.]:
					board.append(measure(train,8131,[fast,bait,decay,gap],ref))
	board.sort_custom(func(a,b):return a.loss<b.loss)
	var selection=traces(143211,4)
	var neutral=control(selection,143211)
	var validation=[]
	for entry in board.slice(0,8):
		validation.append(measure(selection,143211,entry.policy,neutral))
	validation.sort_custom(func(a,b):return a.loss<b.loss)
	var chosen=validation[0].policy
	var unseen=traces(913741,4)
	var held=control(unseen,913741)
	var result=measure(unseen,913741,chosen,held,true)
	var live=result if chosen==LIVE else measure(unseen,913741,LIVE,held,true)
	var audit=traces(1660003,64)
	var confirmation=measure(audit,1660003,LIVE,control(audit,1660003),true)
	var report={"confirmation":confirmation,"train":board,"validation":validation,"recommended":result,"current":live,"hands":total}
	var file=FileAccess.open("res://Atelier/Balans/strategii.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	for x in [result,live,confirmation]:
		print("policy ",x.policy," gap ",x.gap," mean change ",x.mean_change," worst ",x.worst," fakes/min ",x.per_min)
		if x.rows.size()!=80 or not is_finite(x.loss):errors+=1
	print("STRATEGII ",board.size()," variants ",total," hands errors ",errors)
	quit(errors)
