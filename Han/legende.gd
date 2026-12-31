extends RefCounted

# Two irreversible branches for each stable card ID. "Peste III" keeps rank III.
const CHOICES=[
 ["Izvorul|−25 alcool, fără cost de limită.","Carafa interzisă|−50 alcool, −15 limită."],
 ["Triplete|Peste III, mai descoperi două cești.","Surorile|Peste III, scut 8."],
 ["Panorama|Descoperi toate ceștile.","Privirea rece|Peste III, scut 10."],
 ["Pâinea casei|−22 alcool, fără cost de limită.","Ospăț|−35 alcool, −6 limită."],
 ["Negustorul|Spargi o ceașcă și iei 14 lei.","Schija|Spargi o ceașcă, rivalul ia +12 după băut."],
 ["Paharul plin|Impui ținta cu +10.","La schimb|Impui ținta cu +4 și ai scut 12."],
 ["Contaminare|+12 în toate ceștile.","Otrava lui Bora|+25 într-o ceașcă. Ignoră scutul."],
 ["Porțelan|Protecție și −10 alcool fără cost de limită.","Ricoșeu|Protecție și +12 rivalului după băut."],
 ["Casa vede|Amesteci și vezi toate ceștile.","Serviciu|Amesteci, vezi două cești și iei 10 lei."],
 ["Clocot|Rivalul ia +21 după băut.","Abur|Rivalul ia +13 după băut. Ai scut 10."],
 ["Aurora|Vezi toate ceștile cu cel mult 8 puncte.","Lumina vieții|Cea mai slabă devine apă care scade cel puțin 10."],
 ["Zale|Scut 24.","Mănușa de jar|Scut 14 și +9 rivalului după băut."],
 ["Iarna veșnică|Ținta devine apă.","Viscolul|Înjumătățești toate ceștile, rotunjit în sus."],
 ["Ospățul|Rivalul bea trei cești. Ai nevoie de patru pe masă.","Oglinda|Rivalul bea două. Blochezi jumătate din punctele băute de el."],
 ["Zaț limpede|Vezi toate ceștile.","Prevestire|Vezi cele mai tari trei cești și blochezi următorul atac și tarot."],
 ["Clarul lunii|Vezi toate ceștile și iei 8 lei.","Eclipsa|Vezi toate ceștile și ai scut 10."],
 ["Echilibru|Transferi jumătate din diferență plus 6, fără cost de limită.","Verdict|Transferi jumătate din diferență plus 14, −6 limită."],
 ["Dublă pecete|Blochezi atacul și tarotul la două palme pierdute.","Respiro|O blocare și −10 alcool fără cost de limită."],
 ["Chitanța|Iei 18 lei.","Avans|Iei 10 lei și ai scut 10."],
 ["Ultima cursă|−32 alcool, −3 limită.","Fără bilet|−45 alcool, −8 limită."],
 ["Rest exact|Transferi până la 18 fără cost de limită.","Datoria|Transferi până la 26, −6 limită."],
 ["Cerbul alb|Scut 18 și +6 rivalului.","Vânătoarea|Scut 9 și +16 rivalului."],
 ["Vadul|−14 alcool și +9 rivalului.","Viitura|−6 alcool și +18 rivalului."],
 ["Copistul|Copiezi ultima carte adversă și iei 10 lei.","Pergamentul|Copiezi ultima carte adversă și ai scut 16."],
 ["Haita|Următoarele două atacuri la palmă sunt triple.","Colțul|Următorul atac la palmă este de 6 ori mai tare."],
 ["Fier roșu|−30 limită adversă până la finalul duelului.","Oțel|−21 limită adversă și scut 12."],
 ["Toamna lungă|Rivalul ia +6 pe mână, 5 mâini.","Mustul|Rivalul ia +12 pe mână, 2 mâini."],
 ["Concentrat|Triplezi o ceașcă. Ignoră scutul.","Distilat|Dublezi două cești."],
 ["Pe caiet|Schimbi până la 28 alcool în tot atâția lei.","Bacșișul|Schimbi până la 18 alcool în câte 2 lei pe punct."],
 ["Biblioteca|Alegi una din cinci cărți și iei 10 lei.","Fila de aur|Alegi una din patru cărți și ai scut 14."],
 ["Grațiere|O salvare cu 20 de puncte rămase.","Evadare|O salvare cu 8 puncte rămase. Primești imediat o blocare."]
]
const FAMILIES=["Matei","Robi","Nicu","Cipri","Bora","Purcar","vr","Petruț"]
const REWARD={2:23,1:24,0:25,6:26,3:27,4:28,5:30}
const TOLERANCE=[10,5,0,25,30,35,15,25]
const AI_RANK=[2,1,1,3,3,4,2,3]

static func branch(d,id):
	return d.get("paths",{}).get(id,0) if d.card_levels.get(id,1)==4 else 0

static func name_for(id,path):
	return TranslationServer.translate(CHOICES[id][path-1].get_slice("|",0))

static func detail(id,path):
	return TranslationServer.translate(CHOICES[id][path-1].get_slice("|",1))

static func targets(id,rank,path,count):
	if id==6:
		if path>0:return 0 if path==1 else 1
		return ceili(count*(rank+2)/10.)
	if id==27:return 2 if path==2 else 1
	if id==12 and path==2:return 0
	return 1 if id in [1,2,4,5,7,12] else 0

static func ai_rank(seat,ratio):
	return AI_RANK[seat]+int(seat in [1,4,6] and ratio>=.46)

static func ai_path(id,ratio):
	# A threatened rival prioritises defence. Reserve triple orders for the player.
	if id==13:return 2
	if id in [6,12,27]:return 1
	if id in [0,3,7,11,16,19,20,21,22,30]:return 1 if ratio>.55 else 2
	return 2 if ratio>.55 else 1

static func dose(amount,seat):
	return roundi(amount*(100-TOLERANCE[seat])*.01) if amount>0 else amount

static func special(id,r):
	var p=r-1
	if TranslationServer.get_locale().begins_with("en"):
		match id:
			6:return "Choose %d%% of cups, rounded up. +%d in each."%[30+p*10,9+p*3]
			10:return ["Reveal the weakest cup.","Reveal the two weakest cups.","Reveal the two weakest cups and reduce both by 3."][p]
			23:return "Copy the last rival card at your own rank."+(" Gain %d shield."%(5*p) if p else "")
			24:return "Multiply your next slap attack by %d."%(p+2)
			25:return "Reduce rival capacity by %d until the end of the duel."%(15+3*p)
			26:return "Your rival takes +%d for 3 hands including this one."%(4+p)
			27:return "Double a cup and add %d."%(p*4)
			28:return "Convert up to %d alcohol into the same amount in lei."%(15+3*p)
			29:return "Pick one of up to %d random unlocked cards."%(3+p)
			30:return "Survive once per duel with %d capacity remaining."%[1,4,8][p]
	match id:
		6:return "Alegi %d%% din cești, rotunjit în sus. +%d în fiecare."%[30+p*10,9+p*3]
		10:return ["Vezi cea mai slabă ceașcă.","Vezi cele mai slabe două cești.","Vezi cele mai slabe două cești și le reduci cu 3."][p]
		23:return "Copiezi ultima carte adversă la rangul tău."+((" Scut %d."%(5*p)) if p else "")
		24:return "Următorul tău atac la palmă este de %d ori mai tare."%(2+p)
		25:return "Limita adversă scade cu %d până la finalul duelului."%(15+3*p)
		26:return "Rivalul ia +%d timp de 3 mâini, inclusiv aceasta."%(4+p)
		27:return "Dublezi tăria țintei și adaugi %d."%(4*p)
		28:return "Schimbi până la %d puncte de alcool în tot atâția lei."%(15+3*p)
		29:return "Alegi o carte dintre %d variante deblocate, dacă sunt disponibile."%(3+p)
		30:return "O dată pe duel rămâi cu un punct în loc să pierzi." if p==0 else "O dată pe duel rămâi cu %d puncte în loc să pierzi."%[1,4,8][p]
	return ""
