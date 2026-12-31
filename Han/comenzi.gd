extends RefCounted

# Physical keys per installation. The same action is used for held keys and taps.
const JAB=-1
const ACTIONS=[KEY_W,KEY_S,KEY_A,KEY_D,KEY_SHIFT,KEY_E,KEY_C,KEY_J,
	KEY_F,KEY_SPACE,KEY_G,KEY_Z,KEY_M,KEY_TAB,KEY_K,JAB]
const LABELS=[
	["Înainte","Forward"],["Înapoi","Backwards"],["Stânga","Left"],["Dreapta","Right"],
	["Alergare / eschivă","Sprint / dodge"],["Interacțiune","Interact"],["Privește în spate","Look behind"],["Jurnal","Journal"],
	["Întoarce cartea","Flip a card"],["Palmă / salt / privire la șah","Slap / jump / chess view"],
	["Aruncă o carte","Throw a card"],["Zaruri","Dice"],["Muzică","Music"],
	["Comenzi în luptă","Fight controls"],["Palmă în luptă","Heavy slap"],["Pumn în luptă","Quick punch"]]
var codes={}
var listening=0
var note=""

func _init():reset()

func reset():
	listening=0
	note=""
	for a in ACTIONS:codes[a]=KEY_J if a==JAB else a

func local(ro,en):
	return en if TranslationServer.get_locale().begins_with("en") else ro

func label(a):
	var pair=LABELS[ACTIONS.find(a)]
	return local(pair[0],pair[1])

func text(a):
	var code=codes[a]
	if code==KEY_SPACE:return local("Spațiu","Space")
	return OS.get_keycode_string(code)

func held(a):
	return Input.is_physical_key_pressed(codes[a])

func hints(line,combat=false):
	# A single pass avoids applying a second substitution to a new key name.
	var tokens={"Shift":KEY_SHIFT,"Tab":KEY_TAB,"Space":KEY_SPACE,"Spațiu":KEY_SPACE}
	for a in ACTIONS:
		if a>=KEY_A and a<=KEY_Z:tokens[OS.get_keycode_string(a)]=a
	if combat:tokens.J=JAB
	var re=RegEx.new()
	re.compile("\\b(Shift|Tab|Space|Spațiu|[A-Z])\\b")
	var output=""
	var start=0
	for part in re.search_all(line):
		output+=line.substr(start,part.get_start()-start)
		var word=part.get_string()
		output+=text(tokens[word]) if word in tokens else word
		start=part.get_end()
	return output+line.substr(start)

func matches(e,a):
	return e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==codes[a]

func allowed(code):
	return (code>=KEY_A and code<=KEY_Z) or code in [KEY_SHIFT,KEY_SPACE,KEY_TAB,KEY_CTRL,KEY_ALT,KEY_CAPSLOCK,KEY_BACKSPACE,KEY_COMMA,KEY_PERIOD,KEY_SLASH,KEY_SEMICOLON,KEY_APOSTROPHE,KEY_BRACKETLEFT,KEY_BRACKETRIGHT]

func conflict(a,code):
	for b in ACTIONS:
		if b!=a and codes[b]==code:
			# J opens the book on foot and punches only in the fighting game.
			if a in [JAB,KEY_J] and b in [JAB,KEY_J]:continue
			return b
	return 0

func assign(code):
	if not listening:return false
	if not allowed(code):
		note=local("Tastă rezervată. Alege alta.","Reserved key. Choose another.")
		return false
	var other=conflict(listening,code)
	if other:
		note=local("Deja folosită pentru ","Already used for ")+label(other)
		return false
	codes[listening]=code
	listening=0
	note=local("Comandă schimbată.","Key updated.")
	return true

func restore(config):
	reset()
	for a in ACTIONS:
		var value=config.get_value("keys",str(a),codes[a])
		if value is int and allowed(value):codes[a]=value
	for a in ACTIONS:
		if conflict(a,codes[a]):
			reset()
			break

func save(config):
	for a in ACTIONS:config.set_value("keys",str(a),codes[a])

# Keep fixed menu, piano, F7 and numeric shortcuts outside this translation.
func event_for(e,combat):
	if not e is InputEventKey:return e
	var key=e.physical_keycode
	var action=KEY_NONE if key in ACTIONS else key
	for a in ACTIONS:
		if (a==KEY_J and combat) or (a==JAB and not combat):continue
		if codes[a]==key:
			action=KEY_J if a==JAB else a
			break
	if action==key:return e
	var mapped=e.duplicate()
	mapped.physical_keycode=action
	return mapped
