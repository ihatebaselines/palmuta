extends Node

# Only connect to the local desktop client. No login, account data or bot token.
const APP_ID="1390397534916051057"
const BRIDGE="Han/Discord/Prezenta.exe"
const ROOMS={
	"cellar":["În beciul hanului","Exploring the cellar"],
	"landing":["La etaj","Exploring the guest rooms"],
	"stairs":["Pe scările hanului","On the stairs"],
	"hidden":["Într-o cameră ascunsă","Exploring a hidden room"],
	"woods":["Prin Pădurea Hoia","Exploring Hoia Forest"],
	"chess":["Șah cu Răzvan","Playing chess with Răzvan"],
	"lab":["În laboratorul C1","In the C1 laboratory"],
	"arcade":["În laboratorul C1","In the C1 laboratory"],
	"book":["Răsfoiește cartea hanului","Reading the inn's stories"],
	"chase":["Pe fugă","On the run"],
	"party":["La lăutari","Listening to the band"],
}
var h
var bridge_path=""
var transport={}
var inbox=PackedByteArray()
var connected=false
var started=int(Time.get_unix_time_from_system())
var last_activity={}
var retry_at=0
var next_change=0
var next_poll=0
var serial=0
var confirmed=0

func setup(game):
	h=game
	h.add_child(self)
	bridge_path=ProjectSettings.globalize_path("res://"+BRIDGE) if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().path_join(BRIDGE)
	set_process(OS.has_feature("windows") and not h.test_mode and DisplayServer.get_name()!="headless" and FileAccess.file_exists(bridge_path))

func activity():
	var en=h.velvet.preferences.Limba=="en"
	var details="At Purcar's Inn" if en else "La Hanul lui Purcar"
	var state=("Day %d · Level %d" if en else "Ziua %d · Nivel %d")%[h.current_day()+1,h.data.level]
	if h.mode=="menu" or h.menu.visible:
		details="Hanul lui Purcar"
		state="Main menu" if en else "Meniu principal"
	elif h.mode in ["film","intro"]:
		details="Watching a story" if en else "Urmărește povestea"
	elif h.game_view or h.offer_music or h.sparring>=0:
		details=("Duel with " if en else "Duel cu ")+h.short_name()
		if h.sparring>=0:state="Practice match" if en else "Meci de antrenament"
	elif h.mode in ["bar","servire"]:
		details="At the bar" if en else "La tejghea"
	else:
		var zone=h.orchestra.location()
		if ROOMS.has(zone):details=ROOMS[zone][int(en)]
	return {"type":0,"details":details,"state":state,"timestamps":{"start":started}}

func send_frame(op,body:PackedByteArray):
	var packet=PackedByteArray()
	packet.resize(8)
	packet.encode_u32(0,op)
	packet.encode_u32(4,body.size())
	packet.append_array(body)
	return transport.stdio.store_buffer(packet)

func publish(value):
	serial+=1
	var cmd={"cmd":"SET_ACTIVITY","args":{"pid":OS.get_process_id(),"activity":value},"nonce":str(serial)}
	return send_frame(1,JSON.stringify(cmd).to_utf8_buffer())

func close_bridge(clear=false):
	if not transport.is_empty():
		if clear and connected and OS.is_process_running(transport.pid):publish(null)
		# Closing stdin also shuts down the child if Discord is still running.
		transport.stdio.close()
		transport.stderr.close()
		transport={}
	inbox.clear()
	connected=false
	last_activity={}
	retry_at=Time.get_ticks_msec()+15000

func receive():
	var bytes=transport.stdio.get_length()
	if bytes>0:inbox.append_array(transport.stdio.get_buffer(mini(bytes,65536)))
	while inbox.size()>=8:
		var op=inbox.decode_u32(0)
		var count=inbox.decode_u32(4)
		if count>65536 or op==2:return false
		if inbox.size()<8+count:break
		var body=inbox.slice(8,8+count)
		inbox=inbox.slice(8+count)
		if op==3:
			if not send_frame(4,body):return false
		elif op==1:
			var message=JSON.parse_string(body.get_string_from_utf8())
			if not message is Dictionary or message.get("evt")=="ERROR":return false
			if message.get("evt")=="READY":connected=true
			elif message.get("cmd")=="SET_ACTIVITY":confirmed+=1
	return true

func _process(_delta):
	var now=Time.get_ticks_msec()
	if now<next_poll:return
	next_poll=now+200
	if not h.velvet.preferences.Discord:
		if not transport.is_empty():close_bridge(true)
		retry_at=0
		return
	if transport.is_empty():
		if now<retry_at:return
		retry_at=now+15000
		transport=OS.execute_with_pipe(bridge_path,PackedStringArray([str(OS.get_process_id())]),false)
		if transport.is_empty():return
		var handshake={"v":1,"client_id":APP_ID}
		if not send_frame(0,JSON.stringify(handshake).to_utf8_buffer()):close_bridge()
		next_change=now
		return
	if not OS.is_process_running(transport.pid) or not receive() or (not connected and now>=retry_at):
		close_bridge()
		return
	if connected and now>=next_change:
		var value=activity()
		if value!=last_activity:
			if not publish(value):
				close_bridge()
				return
			last_activity=value
			next_change=now+4200

func _exit_tree():
	close_bridge(true)
