extends RefCounted

# A continuous band behind the floor, two seats for room crossfades, and
# one percussion performance aligned to the attacks in the current duel.
const DUELS=[
	["Fierar","Zale","Nicovala","Potcoava"],
	["Cojoc","Cerdac","Latra","Berbec"],
	["Scantei","Fugar","Furat","Felinare"],
	["Craii","Sarba","Ultimul","Jar"],
	["Hangiu0","HangiuJoc","Comanda","Hangiu1"],
	["Pivnita","Spuma","Datoria"],
	["Cipri","Pinten","Herceg"],
	["Trei","Rocada"],
	["Datoria","Viitura","Pivnita"]
]
const ROOMS={
	"stairs":["Scara","Vizeta"],"landing":["Somn","Pridvor"],
	"taproom":["Rand","PeLoc","Hanul","Brau","Ulita"],"cellar":["Boltile","Vizeta"],
	"hidden":["Butoi","Vizeta"],"chess":["Trei","Rocada"],
	"book":["Autor","Vr"],"garden":["Livada"],"chase":["Nota","Goana"],
	"lab":["Ora","Goana"],"arcade":["Restanta","Goana"],"party":["Picatura"],
	"stage":["Batuta","Platesc","PeLoc","Hora","Brau","Sarbatoare"],"outdoor":["Ninge","Panda"],
	"woods":["Urma"],"cover":["Ulcioare","Poveste","Pridvor"]
}
var h
var band
var rooms=[]
var current=0
var channel_zones=["",""]
const CROSSFADE=1.36
var room=""
var playing=""
var requested=false
var counters={}
var drum
var backing=null
var drive=0.
var presence=0.
var ritual_gain=1.
var cover=0
var decks=[]
var free_decks=[]

func setup(game):
	h=game
	band=h.get_node("HanAudio")
	band.bus="DinSala"
	rooms=[h.get_node("Mister"),h.sprint.music]
	for seat in rooms:
		seat.bus="MuzicaHan"
		seat.stop()
		seat.volume_db=-65.
	band.stop()
	band.volume_db=-65.
	drum=AudioStreamPlayer.new()
	h.add_child(drum)
	drum.bus="MasaHan"
	drum.volume_db=-65.
	for row in DUELS:
		decks.append(row.duplicate())
		# Preview the new performance first without advancing the campaign rotation.
		var live=row.duplicate()
		live.append(live.pop_front())
		free_decks.append(live)

func next_song(zone):
	var pool=ROOMS[zone]
	var k=int(counters.get(zone,0))
	counters[zone]=posmod(k+1,pool.size())
	return pool[k]

func encounter(who,practice=false):
	return (free_decks[who] if practice else decks[who]).duplicate()

func confirm_encounter(who,practice):
	var sequence=free_decks[who] if practice else decks[who]
	sequence.append(sequence.pop_front())

func tune(name):
	return load("res://Sunete/"+name+".ogg")

func book_band(name,order=false):
	requested=order
	band.stream=tune(name)
	band.play()

func band_weight(p):
	var stairs=smoothstep(-3.2,-4.75,p.x)*smoothstep(3.2,.95,absf(p.z-2.46))
	var below=clampf(-p.y/3.2,0.,1.)
	var close=1.-smoothstep(2.,13.8,Vector2(p.x+11.,p.z-16.48).length())
	return clampf(.13*stairs*(1.-below)+below*(.47+.53*close),0.,1.)

func floor_at(p):
	if p.x>22. and p.y>3.:return "hidden"
	if p.y< -3.08:return "hidden" if p.z>17.83 and absf(p.x+7.)<2.1 else "cellar"
	if p.y>3.48:return "hidden" if p.z< -17.72 else "landing"
	if absf(p.y)>.045:return "stairs"
	return "taproom"

func quiet_floor():
	# Pause paid dedications. No room or old percussion should enter the deal.
	presence=0.
	if band.playing:band.stream_paused=true
	band.volume_db=-65.
	for channel in rooms:
		channel.stop()
		channel.volume_db=-65.
	room=""
	playing=""
	stop_drums()

func stop_drums():
	drum.stop()
	drum.volume_db=-65.
	drive=0.
	backing=null

func location():
	# F7 teleports the player to a different table to show the rules. That
	# movement should never cue a few seconds of the destination's playlist.
	if h.game_view or h.sparring>=0 or h.offer_music:return ""
	if h.mode in ["menu","tv","vise","pian"] or (h.fx_show and h.fx_from_title):return ""
	if h.mode=="intro" and h.intro<20.2:return ""
	if h.mode=="vis":
		if not h.bar.world:return ""
		if h.bar.dream_id in [h.bar.FOREST,h.bar.RIVER]:return "woods"
		return "arcade" if h.bar.world.state in ["arcade","out"] else "lab"
	if h.mode=="fuga":return "chase"
	if h.mode=="film" and h.cutscene and h.cutscene.index in [h.Route.HOME,h.Route.BANK]:return ""
	if h.mode=="film" and h.cutscene and h.cutscene.index==9:return "garden"
	if h.mode=="sah" or (h.mode=="dialog" and h.person=="Sah"):return "chess"
	if h.mode=="file" or (h.mode=="dialog" and h.person=="File"):return "book"
	var zone=floor_at(h.player.position)
	if h.data.shots>0 and not h.data.lost and zone=="taproom" and h.mode!="film":return "party"
	return zone

func tick(dt):
	if h.skip_sound:return
	var enabled=h.songs and not h.mute
	var zone=location()
	var paused=h.mode=="vis" and h.bar.world and h.bar.world.paused
	var live=zone in ["taproom","landing","stairs","cellar","hidden","party"]
	if h.mode=="menu" and h.velvet.screen!="player" and enabled and h.track_ending():
		cover=(cover+1)%ROOMS.cover.size()
		h.score(ROOMS.cover[cover])
	if live and enabled:
		if band.stream_paused:band.stream_paused=false
		if not band.playing or band.get_playback_position()>=band.stream.get_length()-.09:
			book_band(next_song("stage"))
	var f=1.-exp(-dt*4.4)
	var target=band_weight(h.player.position) if live else 0.
	if zone=="hidden":target*=.09
	if requested and live:target=1.
	presence=lerpf(presence,target,f)
	if h.lowpass:h.lowpass.cutoff_hz=lerpf(320.,19200.,pow(presence,2.38))
	var duck=.57 if h.mode=="dialog" else 1.
	var stamping=h.mode=="evolution" and h.evolutions and h.evolutions.stage.ritual.active
	ritual_gain=lerpf(ritual_gain,.26 if stamping else 1.,1.-exp(-dt*(15. if stamping else 4.)))
	var gain=.37*duck*ritual_gain if enabled else 0.
	band.volume_linear=gain*pow(presence,1.36)
	if (not live or not enabled) and band.playing and not band.stream_paused and band.volume_db< -57.:
		band.stream_paused=true
	var seat=rooms[current]
	var is_next=seat.playing and seat.get_playback_position()>=seat.stream.get_length()-CROSSFADE
	if enabled and not paused and zone!="" and (zone!=channel_zones[current] or not seat.playing or is_next):
		# When the player doubles back on a step, bring the outgoing track back
		# up from its current playhead. Keep its position in the room's rotation.
		current=1-current
		seat=rooms[current]
		var returning=channel_zones[current]==zone and seat.playing and seat.get_playback_position()<seat.stream.get_length()-CROSSFADE
		if returning:
			playing=seat.stream.resource_path.get_file().get_basename()
		else:
			playing=next_song(zone)
			channel_zones[current]=zone
			seat.stop()
			seat.stream=tune(playing)
			seat.volume_db=-65.
			seat.play()
	room=zone
	var amp=gain*(1.-smoothstep(.17,.95,presence)) if live else gain
	if zone=="lab":amp*=.65
	if zone=="woods":amp*=lerpf(.39,.14,h.bar.world.duck)
	for channel in rooms:
		if channel.stream_paused!=paused:channel.stream_paused=paused
		var aim=amp if channel==seat and zone!="" else 0.
		if not paused:
			channel.volume_linear=lerpf(channel.volume_linear,aim,1.-exp(-dt*(2.8 if aim>0 else 3.8)))
			if aim==0. and channel.volume_db< -57 and channel.playing and (channel!=seat or zone=="" or not enabled):channel.stop()
	var source=null
	var level=0.
	if h.game_view and not h.quick_cup and h.duel_set.size()>0:
		source=h.get_node("Muzica")
		level=float(h.rival)/maxf(h.cap,1.)
	elif zone=="chess" and h.mode=="sah":
		source=seat
		level=h.upper.chess.glasses*9./110.
	update_drums(source,level,dt,enabled)

func update_drums(source,level,dt,enabled):
	var aim=.38*smoothstep(.43,.64,level)+.62*smoothstep(.7,.93,level)
	drive=lerpf(drive,aim,1.-exp(-dt*3.1))
	if not enabled or not source or not source.playing or drive<.002:
		if drum.playing:drum.stop()
		drum.volume_db=-65.
		backing=null
		return
	if backing!=source.stream:
		backing=source.stream
		var path="res://Sunete/Ritm"+backing.resource_path.get_file()
		drum.stop()
		drum.volume_db=-65.
		drum.stream=load(path) if ResourceLoader.exists(path) else null
	if not drum.stream:return
	var pos=source.get_playback_position()
	if not drum.playing or absf(drum.get_playback_position()-pos)>.066:drum.play(pos)
	# Leave space for the featured instrument. Only a beat-matched accent.
	drum.volume_linear=source.volume_linear*drive*.42
