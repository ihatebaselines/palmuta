extends RefCounted

# Indices are permanent save IDs, shared by bottles, cards and glass positions.
const MIN=[20,14,0,10,8,17,24,7,9,22,0,6,9,15,12,23,26,10,3,33,18,11,12,10, 12, 22, 18, 24, 15, 12, 35]
const ART=[
	"04-carafa","12-gemenii","08-ochiul-de-sticla","17-chifla","02-cioburi-cu-noroc","15-schimbul-de-tura","11-picatura-de-bora",
	"13-farfurioara","01-chelnerul","10-ibricul","07-licuriciul","19-manusa","09-gheata","03-pentru-doi","05-cititoarea-in-zat",
	"18-al-treilea-ochi","06-cantarul","14-dopul","20-bonul-de-ieri","22-ultimul-tramvai","16-restul-va-rog","23-cerb","24-somes","25-papirusul", "26-lupul", "27-nicovala", "28-blestem", "29-supradoza", "30-nota", "31-manuscrisul", "32-condamnatul"]
const TITLES=["Carafa","Gemenii","Ochiul de sticlă","Chifla","Cioburi cu noroc","Schimbul de tură","Picătura de Bora","Farfurioara","Chelnerul","Ibricul","Licuriciul","Mănușa","Gheața","Pentru doi","Cititoarea în zaț","Al treilea ochi","Cântarul","Dopul","Bonul de ieri","Ultimul tramvai","Restul, vă rog","Mestervadász","Curentul Someșului","Papirusul", "Lupul", "Nicovala", "A szőlő átka", "Supradoza", "Nota de plată", "Manuscrisul", "Condamnatul"]
const DESCS=[
	"Scazi 20 din alcoolemie. Limita scade cu 8 până la finalul duelului.",
	"Vezi ținta și o geamănă. Dacă e unică, bei din ea cu 2 puncte mai puțin.",
	"Privește în ceașca aleasă. Vezi exact ce vei primi.",
	"Scazi 12 din alcoolemie. Limita scade cu 4 până la finalul duelului.",
	"Spargi o ceașcă. Trebuie să rămână destule pentru amândoi.",
	"Adversarul primește ceașca aleasă în loc să decidă el. Trebuie să alegi primul.",
	"Întărești 30% din cești cu 9 puncte.",
	"Acoperă o ceașcă pentru tine. Dacă o bei, nu crește alcoolemia.",
	"Purcar schimbă conținutul ceștilor rămase și ascunde din nou indiciile.",
	"Adversarul primește încă 7 puncte după ce bea.",
	"Vezi cea mai slabă ceașcă.",
	"Scut de 8 puncte pentru ceașca ta.",
	"Înjumătățește tăria ceștii alese. Apa rămâne apă.",
	"Adversarul bea două cești. Trebuie să alegi primul.",
	"Vezi cea mai tare băutură rămasă pe masă.",
	"Descoperi conținutul tuturor ceștilor. Plătești 6 lei.",
	"Împarți în două diferența dintre voi. Folosește-o când ai mai mult de pierdut.",
	"La următoarea palmă pierdută în duel, blochezi atacul și tarotul rivalului.",
	"Primești 4 lei din bacșișul de ieri.",
	"Scazi 25 din alcoolemie. Limita scade cu 10 până la finalul duelului.",
	"Dai restul casei. Adversarul preia până la 12 din punctele tale.","Scut de 5 puncte. Rivalul primește +4 după ce bea.","Scazi 4 puncte și pui încă 5 în ceașca rivalului.","Copiază ultima carte adversă.", "Dublează următorul atac la palmă.", "Reduce limita adversă cu 15.", "+4 rivalului timp de 3 mâini.", "Dublează o ceașcă.", "Schimbă 15 puncte în 15 lei.", "Alege una din trei cărți.", "Supraviețuiești cu un punct rămas."]
const TARGETED=[1,2,4,5,6,7,10,12,27]
const TESTS=["Mâna clasică","Ticăitul ceasului","Dublu sau nimic","Stingerea","Prima ninsoare","Fântâna seacă","Foc și apă","Pe datorie","Încă cinci","Nouă în plus","Fără hamburger","Triplu sau nimic"]
const WATER={4:6,5:9,6:5}
const RULES=[
	"La pereche ori 7 – A – 7, pune palma. Câștigătorul alege primul.",
	"Ai cu 100 ms mai puțin timp pentru palmă.",
	"Tărie dublă.",
	"Amândoi jucați cu limita redusă cu 8. Lumina scade odată cu miza.",
	"Ninsoarea schimbă o băutură în apă.",
	"Artesia cea mai puternică. Restul primesc +3.",
	"Celelalte cești au câte 15 puncte.",
	"Un leu pe secundă rămasă din primele cinci când prinzi palma.",
	"Fiecare băutură primește +5.",
	"Fiecare băutură primește +9.",
	"Numai perechile consecutive dau dreptul la palmă. Figurile se joacă normal.",
	"Fiecare ceașcă are tărie triplă."]
const LEVELS=[3,2,1,5,6,6,4,5]
const STYLES=["Atacă des. Când prinde palma, îți întărește ceașca.","Joacă defensiv. Caută apa când se apropie de limită.","Te-a urmărit cu felinarul. Acum îți lasă prima carte.","Devine mai rapid pe măsură ce bea, atacă și servește Bora în primele trei mâini.","","Schimbă regula la fiecare mână. Atenție la Dop.","Sticla de apă e a lui. Urmărește ceștile și schimbă ritmul.","Când ia palma, curentul îi apără ceașca și o întărește pe a ta."]
static func art(i):return "res://Tarot/"+ART[i]+(".tres" if i>=23 else ".png")
