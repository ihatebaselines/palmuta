extends Node2D
const ACTIUNI=["vorba","ras","palma","ceasca","tarot","nervi","ametit","ultima","ko","gest"]
const NUME=["Vorbește","Râde","Palmă","Ceașcă","Tarot","Furie","Amețeală","Ultima palmă","K.O.","Gest personal"]
var ales=0
func _ready():
	for ch in $Actori.get_children():
		ch.animation_finished.connect(ch.play.bind("asteptare"))
		ch.set_frame_and_progress(0, .13*ch.get_index())
func gest(i:int,id:int):
	var ch=$Actori.get_child(i)
	var act=ACTIUNI[id]
	if not ch.sprite_frames.has_animation(act):return false
	ch.stop()
	ch.play(act)
	return true
func _unhandled_input(e):
	var k=-1
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		var p=get_local_mouse_position()-Vector2(10,0)
		if p.x<0 or p.x>=1260 or p.y>=662 or p.y<0:return
		ales=int(p.x/420)+3*int(p.y/331)
		k=9
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_SPACE:k=9
		elif e.keycode>=KEY_1 and e.keycode<=KEY_9:k=e.keycode-KEY_1
	if k<0:return
	var label=get_node("Nume"+str(ales)).text
	if gest(ales,k):
		$Ajutor.text=label+"   ·   "+NUME[k]+"     |     1 Vorbă   2 Râs   3 Palmă   4 Ceașcă   5 Tarot   6 Furie   7 Amețeală   8 Ultima   9 K.O.   Spațiu Gest"
	else:
		$Ajutor.text=label+"   ·   Gest disponibil doar adversarilor. Alege 1–4, 6, 7 sau Spațiu."
