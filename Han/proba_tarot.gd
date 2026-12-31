extends RefCounted

# A single, isolated cast. Never pass the campaign, opponent memory, wallet,
# scene cups or the global RNG to a preview.
const Rules=preload("res://Han/tarot.gd")
const FIRST=[4,8,16,24,8,11]
var doses=FIRST.duplicate()
var table_ids=[0,1,2,3,4,5]
var data={"coins":0,"alcohol":62,"card_levels":{},"paths":{},"unlocked":range(31)}
var legacy=Rules.new_duel()
var mind={"aside":{}}
var known=[]
var hand=[]
var twin_discounts={}
var reveal=false
var reveal_idx=-1
var me=62
var rival=36
var own_cap=100
var cap=100
var shield=0
var rage=0
var duel_tax=0
var cork_guard=0
var gift_strength=0
var forced=-1
var safe=-1
var extra=false
var double_guard=0
var tarot_limit=2
var perk=""
var targets=[]
var tray=[]
var samples=[]

# Empty view handles for the broken cup. Its visible shards are animated by
# the same renderer as the actual duel, after applying the card.
class StandIn:
	func hide():pass

func _init(id:int,path:int,focus:int):
	data.paths[id]=path
	data.card_levels[id]=4
	legacy.last_foe=11
	if id==4:
		tray.resize(6)
		samples.resize(6)
		tray[focus]=StandIn.new()
		samples[focus]=StandIn.new()
	for i in Rules.count(self,id):
		targets.append((focus+i)%6)
	Rules.apply(self,id,targets[0] if targets else -1,true,targets,true)

func rank_of(_id):return 4
func power(_id):return 0
func available():return range(doses.size()).filter(func(n):return doses[n]>=0)
func dilute(_before,_after):pass
func sound(_tag):pass
func show_more(count):
	for i in [3,0,4,5,2,1]:
		if count<=0:break
		if i not in known:
			known.append(i)
			count-=1

func summary():
	var parts=[]
	if me!=62 or own_cap!=100:parts.append(tr("Tu %d/%d")%[me,own_cap])
	if rival!=36 or cap!=100:parts.append(tr("Rival %d/%d")%[rival,cap])
	if shield:parts.append(tr("Scut +%d")%shield)
	if data.coins:parts.append("+%d lei"%data.coins)
	if rage:parts.append(tr("După băut +%d")%rage)
	if cork_guard:parts.append(tr("Blocări ×%d")%cork_guard)
	if legacy.options:parts.append(tr("Cărți la alegere ×%d")%legacy.options.size())
	if hand:parts.append(tr("Copie") + " · "+tr(Rules.R.TITLES[hand[0]]))
	if extra:parts.append(tr("Cești ×%d")%(3 if legacy.triple else 2))
	return "     ◆     ".join(parts)
