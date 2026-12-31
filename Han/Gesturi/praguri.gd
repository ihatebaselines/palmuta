extends RefCounted
# A short camera accent layered onto the current walking pose. Never owns
# the camera, so a conversation, a turn or a reversed crossing can interrupt.
var h
var zone=""
var previous=Vector3.ZERO
var elapsed=1.
var cancelled=false
var grade=Vector3.ZERO
var pitch_bias=0.
var previous_pulse=0.
var energy=0.
const LENGTH=.65
const TONES={
	"cellar":Vector3(-.085,-.037,.018),"landing":Vector3(.034,.009,-.032),
	"bath":Vector3(-.059,.0,.033),"hidden":Vector3(-.1,-.068,.034),
	"bed":Vector3(.05,.014,-.045),"entrance":Vector3(-.04,-.01,.03)
}
func classify(p):
	var floor_id=h.orchestra.floor_at(p)
	if floor_id=="landing" and p.z< -8.407:
		return "bath" if p.z< -14. else "bed"
	if floor_id=="taproom" and p.z>3.59:return "entrance"
	if floor_id=="cellar" and p.z<1.35:return "bath"
	return floor_id

func tint(p):
	if zone=="stairs":
		return TONES.cellar*clampf(-p.y/3.2,0.,1.)+TONES.landing*clampf(p.y/3.6,.0,1.)
	return TONES.get(zone,Vector3.ZERO)

func clear():
	zone=""
	elapsed=1.
	energy=0.
	grade=Vector3.ZERO
	h.film.set_shader_parameter("prag",Vector4.ZERO)

func steer():
	cancelled=true

func walk(dt):
	var pos=h.player.position
	var next=classify(pos)
	if zone=="" or pos.distance_squared_to(previous)>1.:
		zone=next
		grade=tint(pos)
		elapsed=1.
		energy=0.
	elif next!=zone:
		zone=next
		previous_pulse=energy
		elapsed=0.
		cancelled=false
		pitch_bias=-.079 if next=="stairs" and pos.y<0 else (.049 if next=="stairs" else .019)
	previous=pos
	elapsed=minf(1.,elapsed+dt/LENGTH)
	var s=elapsed*elapsed*(3.-2.*elapsed)
	energy=previous_pulse*(1.-s)+sin(PI*s)*(1.-previous_pulse*.55)
	grade=grade.lerp(tint(pos),1.-exp(-7.3*dt))
	h.film.set_shader_parameter("prag",Vector4(grade.x,grade.y,grade.z,energy))
	if cancelled or h.motion!=0:return
	h.cam.fov-=3.6*energy
	h.cam.rotation.x+=pitch_bias*energy
	h.cam.position.y+=.018*energy
