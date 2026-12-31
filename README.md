# Pălmuța · Hanul lui Purcar

Pornește pe acest calculator cu [Pornește jocul](Porneste.cmd). Din Godot 4.7.2 deschide [proiectul](project.godot) și apasă **F5**. Dacă jocul e deja pornit, oprește sesiunea veche și deschide-o din nou.

**Joc nou** îți permite să alegi unul dintre cele trei locuri și dificultatea. Înainte de a înlocui o salvare, jocul păstrează o copie. În **Salvări** poți încărca altă partidă sau copia partida activă într-un loc liber. Salvezi progresul în `user://hanul_1.cfg`, `hanul_2.cfg` și `hanul_3.cfg`. O mână în desfășurare nu se salvează.

## Moștenirea Hanului

**Prima partidă** începe cu o lecție opțională când accepți provocarea lui Matei. **F** întoarce o carte, iar **Spațiu** dă palma. Lecția folosește tastele tale dacă le-ai schimbat. Exersezi perechea, sandvișul, Licuriciul și alegerea ceștii. **Esc** sare peste lecție. O poți relua în jurnal din **Învață Pălmuța**. Tasta afișată este **T**. Dacă ai rezervat-o deja pentru jurnal sau muzică, jocul alege **U** sau **H**. Lecția nu cheltuie bani și nu afectează statisticile.

**[Bara de XP](Atelier/Mostenire/Progres-jurnal.png)** se umple la deschiderea jurnalului. La fiecare 100 XP urci un nivel, până la 20. O victorie contra unuia dintre cei cinci datornici, a lui Purcar sau a lui Petruț aduce cel puțin un nivel. Prima victorie contra lui Mocan și fiecare contract îndeplinit adaugă câte 25 XP. Câștigi 50 XP la fiecare rang de carte cumpărat și 25 XP pentru un loc în mână, un rang de păcat, un talent de tablou ori o îmbunătățire a clarității. La nivelul 5 apare sigiliul IV. Dacă sari de la 4 la 6, îl primești la fel.

**La bar** alege **Sticle, contracte și revanșe → Registru**. Poți accepta un contract pe zi pentru 15–50 lei, memora trei comenzi pentru 10, 20 și 30 lei sau cere o revanșă unui rival învins. Revanșele plătesc 50%, 30%, 15%, apoi 5% din premiul rivalului, separat pentru fiecare adversar și zi. Miza opțională de 10, 25 sau 50 lei se scade la înscriere. La victorie primești de două ori miza plus premiul. Renunțarea sau înfrângerea consumă miza inclusiv pe Ușor.

**La lada de lângă bar** alege **Întărește o carte**. De la nivelul 5, pentru orice carte deblocată de rang III, poți [alege o evoluție din două](Atelier/Mostenire/alegere.jpg). Rangul IV costă 60 lei și alegerea rămâne fixă pentru seria curentă. Toate cele 31 de cărți costă împreună 1.550 lei până la III sau 3.410 lei până la IV. Băuturile deblocate intră automat în selecția mesei. Poți cere o anumită sticlă în prima ofertă.

| Prima victorie | Băutură | Carte | Lei | Reducerea alcoolului din cești |
|---|---|---|---:|---:|
| Matei | Paper Whiskey | Papirusul | 70 | 0% |
| Robi | Amaretto | Lupul | 90 | 5% |
| Nicu | Jäger cu Fanta | Nicovala | 100 | 10% |
| Cipri | Tokaji Aszú | A szőlő átka | 120 | 15% |
| Bora | SpecialBora | Supradoza | 140 | 25% |
| Mocan | Someș Votka | Curentul Someșului | 90 | 25% |
| Răzvan | Turneul de șah | Încă 30–100 lei la prima victorie pe fiecare treaptă rămasă | 90 | — |
| Purcar | Malibu | Nota de plată | 150 | 30% |
| Petruț | Absintul Temniței | Condamnatul | 200 | 35% |
| vr, cele trei probe | Sake | Manuscrisul | — | — |

**La masă**, Picătura de Bora întărește 30%, 40% sau 50% din cești cu 9, 12 sau 15 puncte, până la 30. Numărul se rotunjește în sus. Alege ceștile una câte una. Poți anula cu Esc înainte de ultima țintă. Licuriciul descoperă cea mai slabă ceașcă, apoi cele mai slabe două. La III scade ambele valori cu 3. Atacurile directe de tarot trec de toleranța la băutură. Adversarii pot combina cărți după ce le-au obținut, iar Purcar și Petruț ajung la IV.

**În jurnal**, cărțile se colorează când le primești. În salvările anterioare, jocul verifică victoriile din campania curentă pentru a debloca sticlele fără a plăti din nou premiile. „Foiță de aur” se obține la prima evoluție legendară, iar „Moștenirea hanului” când ai descoperit cele opt cărți noi.

[Rezultate pe adversari](Atelier/Mostenire/dueluri-xp.csv) · [Simularea economiei](Atelier/Mostenire/update-economie.txt) · [Cum sunt făcute simulările](Atelier/Mostenire/Verificari.md)

## Unde găsești noutățile

La începutul unei partide, [autobuzul intră în Gilău](Preview/Finaluri/Prolog-Gilau.mp4). Pe **Calitate**, camera coboară peste râu, apoi urmărește autobuzul pe lângă [casele țărănești cu prispe luminate](Preview/Finaluri/Intrare-Gilau.jpg). După ce cobori, mergi pe uliță până la Matei. Poți revedea scena din **Joc nou → Revăd doar filmul**. În reluare, personajul merge singur până la Matei.

În timpul explorării, **J** și **Esc** deschid [jurnalul](Preview/Bolta/JurnalPauza.jpg). Poți relua jocul din același loc, deschide colecția sau schimba setările. Pentru indiciile despre Mara alege **Firul roșu**. Ține **C** pentru privirea în spate în han, pădure, laborator și cursa lui Ian.

În [Setări](Preview/Bolta/Configurare.jpg) găsești [Schimbă tastele](Preview/Bolta/Taste.jpg) atât înainte de joc, cât și din jurnal. Alege acțiunea, apoi apasă tasta dorită. **Esc** anulează atribuirea, iar **Taste implicite** restabilește comenzile inițiale. Pianul, tastele numerice, meniurile și scurtăturile de test au comenzi fixe. Sensibilitatea mouse-ului se reglează între 10% și 300%. Profilurile **Performanță**, **Echilibrat** și **Calitate** modifică umbrele, rezoluția 3D și MSAA. Reglează separat oricare dintre acestea pentru un profil personalizat. Jocul memorează setările în `user://preferinte.cfg`.

La șah, [tabla și coordonatele](Preview/Bolta/SahAlegere.jpg) se deformează împreună. Urmărește conturul auriu când vezi dublu. [Păhărelele](Preview/Bolta/SahPahare.jpg) stau de o parte și de alta a tablei. Cel care mută ridică paharul și bea.

În campanie, după 750 ml de lichide cumulate, inclusiv apă, jurnalul îți amintește de [toaleta de lângă cadă](Preview/Bolta/Toaleta.jpg) din beci. Folosește **E** sau clic. Vizita nu schimbă alcoolemia. O [halbă](Preview/Bolta/Halba.jpg) are 500 ml. După victoria cu Bora în ziua 5 poți să [ațipești](Preview/Bolta/Atipesc.jpg) la etaj. Alcoolemia și efectele băuturilor se înjumătățesc, iar ziua și progresul la oferta lui Ian rămân la fel.

[Compară lumina înainte și după](Preview/Bolta/Lumini/index.html) · [Masa de lângă scări](Preview/Bolta/Lumini/Salon.jpg) · [Curtea la lumina lunii](Preview/Bolta/Lumini/Curte.jpg)

În **Setări → Umbre în han** alege **Normale** pentru umbrele luminilor apropiate sau **Detaliate** pentru mai multe umbre, inclusiv cele proiectate de lumânarea de pe masa de joc. Dacă jocul sacadează, încearcă **Oprite**. Luminozitatea se reglează separat. Cu **Mișcare** pe **Oprită**, intensitatea flăcărilor și a halourilor rămâne constantă.

[Mița și camera 9 · demonstrație în Godot](Preview/Bolta/Noapte.mp4) · [Pian](Preview/Bolta/Pian.jpg) · [Zaruri](Preview/Bolta/Zaruri.jpg) · [Mița în poală](Preview/Bolta/Poala.jpg)

**Pianul din vestibul** se află între ușile de la intrare, vizavi de grajd. Apasă **E** și cântă cu mouse-ul sau cu **A W S E D F T G Y H U J K**. Poți apăsa mai multe clape simultan. **Tab** schimbă octava, **Spațiu** ține pedala, iar **Esc** te ridică.

**La mese**, privește scaunul, un taburet liber sau banca și apasă **E**. Tot cu **E** te ridici. Cât mergi prin sală, țintește zarurile de pe prima masă din dreapta și apasă **E**. Dacă stai așezat lângă ele, apasă **Z**. Zarurile se rostogolesc, iar suma se citește de pe fețele de sus. Monedele, cărțile aruncate și zarurile au coliziuni proprii. Poți stinge sau reaprinde lumânările aflate la îndemână cu **E**.

**G** aruncă o carte în direcția privirii când te plimbi prin sala mare sau stai pe scaun. Țintește un adversar ca să vezi cum reacționează. Aruncă una spre podea, pe un culoar liber, pentru ca Mița să poată ajunge la ea. Aceste cărți de joacă sunt separate de pachetul duelului.

**Mița** primește un temperament și un adversar pe care nu-l suportă la începutul campaniei. Dacă o sperii alergând spre ea, așteaptă să se calmeze. De la 40 de puncte de încredere îți sare în poală când stai jos și doarme în pat după ce închei ziua. La 60 își face apariția contra rivalului ei, iar la 80 intervine și la celelalte dueluri de la masa principală. Dacă adversarul mai are cel puțin două cărți și pachetul nu se reîmparte, mută o carte de la el la coada teancului tău. Sunt tot 52 de cărți în joc.

**Amețeala** se calculează în funcție de capacitate și de protecția la intoxicație. De la 45% apare sughițul în timpul duelului. De la 75% poți să adormi într-o cameră și să te trezești în alta după ce câștigi o zi. Dacă ușa e încuiată prin legământ, rămâi în cameră. La 80% poți înțelege mieunatul Miței, iar de la 85% ațipești o singură dată pe duel, între mâini. Nicio carte nu se întoarce în timpul somnului.

<details>
<summary>Cum descoperi Camera 9</summary>

Câștigă încrederea Miței până la 60/100 și stinge lumânarea de pe masa centrală. Urcă la etaj înainte de culcare și mergi până la peretele dincolo de camera 8. Intră cu **E**, citește registrul de pe pupitru și întoarce-te pe aceeași ușă. Dacă reaprinzi lumânarea sau închei ziua, intrarea dispare.

</details>

[O seară la han · video în Godot](Preview/Bolta/Seara.mp4) · [Simulator și rezultate pentru fiecare adversar](Preview/Bolta/Strategie.html)

**[Cărți, realizări și statistici](Atelier/Mostenire/album.jpg)** se deschide din jurnal cu **J** sau **Esc** în timpul explorării. Cele 31 de cărți de tarot încep [negre](Preview/Bolta/CartiNegre.jpg) și se colorează la prima primire în campanie, inclusiv din darurile Miței sau dacă le vinzi pe loc. Clic sau săgeți pentru imagine, băutură, rang, prag și efect. Cu **Tab** sau din butonul roșu vezi [cele 18 realizări](Atelier/Mostenire/realizari.jpg). **Esc** te întoarce la jurnal.

Albumul se păstrează separat în fiecare salvare, chiar și după pierderea seriei pe Greu sau Ian. Un joc nou de la zero începe cu un album gol. Probele F7 și F9 nu adaugă descoperiri. Pentru salvările vechi, jurnalul recuperează cărțile jucate pe care le-au reținut adversarii. Celelalte se colorează la următoarea primire.

**[Bilanțul duelului](Atelier/Mostenire/Progres-victorie.png)** apare la victorie sau înfrângere. Arată timpul, mâinile câștigate, precizia, timpul mediu și cel mai rapid răspuns corect, ceștile și cărțile jucate de fiecare, scorul, câștigul net și XP-ul. Câștigul net ia în calcul și miza, schimbările de ofertă și banii din tarot. La Greu și Ian apasă **Continuă** pentru trezirea în beci.

**[Statistici](Preview/Bolta/Statistici.jpg)** se găsește în stânga jos în album. Poți răsfoi cele trei pagini cu **Tab** sau **Shift + Tab**. Din momentul actualizării, jurnalul numără palmele date de tine în campanie, inclusiv greșelile. Timpul mediu și recordul se calculează doar din palmele corecte, de la întoarcerea cărții. Cheltuielile adună plățile efective după reduceri. Penalizările din laborator nu sunt cumpărături.

Volumul include apa și se estimează după recipient. O ceașcă la duel sau un amestec la bar are 100 ml, un păhărel de la ofertă sau de la șahul pentru Elo are 50 ml, iar o halbă de bere are 500 ml. Apa are 100 ml în ceașcă, 250 ml la pahar sau 500 ml în carafă. Antrenamentele și probele nu se adună la statistici.

**[Ian · New Game+](Preview/Bolta/IanPlus.jpg)** se deblochează după victoria cu Bora. Cu salvarea respectivă activă, alege **Joc nou → locul de destinație → Ian · New Game+**. Alege alt loc dacă vrei să păstrezi și partida veche în meniu. Campania reîncepe la Matei, cu banii și obiectele de start. Se păstrează statisticile, colecția de tarot, realizările și amintirile adversarilor. Înainte de victoria cu Bora poți juca **Ian · la limită** de la zero. În această variantă cei cinci rivali au câte 12 puncte în plus la rezistență. Ambele variante trec prin [avertisment](Preview/Bolta/IanAvertisment.jpg), „Ești sigur?” și [confirmarea finală](Preview/Bolta/IanFoarteSigur.jpg). Poți reveni la dificultăți cu **Esc**. Salvarea se schimbă abia când apeși **Da, încep Ian**.

În Ian, fiecare dintre cei cinci rivali ai campaniei propune [o învoială](Preview/Bolta/Invoiala.jpg) înainte de duel. Poți juca și fără ea. Matei îți dă 120 ms în plus cu riscul unei penalizări duble. Robi împarte două cărți de tarot. Nicu oferă o schimbare gratuită pe mână, iar Cipri arată o ceașcă slabă când câștigi mâna. Amândoi primesc rezistență în plus. Bora pornește cu propria carte și plătește încă 24 de lei dacă îl bați.

**Cei opt adversari** țin minte cum joci. Îți urmăresc viteza, reacția la fente, perechile, sandvișurile și tarotul folosit. Dacă te prind grăbit, pot încerca mai multe fente. Urmărește cărțile înainte să dai palma. Fiecare are propriile amintiri, iar la bar circulă zvonuri despre cât de rapid ești. Memoria se actualizează la sfârșitul duelului, separat pentru fiecare salvare. Se păstrează la pierderea seriei și în Ian · New Game+. Se resetează la o partidă începută de la zero. F7, F9 și proba cu o ceașcă nu scriu în memoria campaniei.

**Încrederea Miței** pornește de la 20/100. Primele două mângâieri duse până la capăt într-o zi adaugă câte 10 puncte. Privește-o ca să vezi nivelul. La 40 poți primi o monedă și poți s-o chemi la masă. De la 60, urmărește-o până la un indiciu. Are și 20% șanse să îți aducă o carte de tarot deja deblocată în loc de monedă. O primești la următoarea tragere normală. Limita este un dar pe zi. Când Mița sare pe masă înainte de mâna a doua, întârzie cu 0,24 s următoarea întoarcere liberă a adversarului. Cu mișcarea oprită, Mița rămâne pe podea.

**Privește în jos și apasă E sau clic** pentru a arunca o monedă de pe mese, a ridica ceașca din dreapta și [a citi biletul](Preview/Bolta/SubCeasca.jpg) sau a bate pe marginea mesei de joc. Mișcarea lichidului depinde de accelerație și de înclinarea ceștii. Tranziția de la prag durează 0,65 s. Poți întrerupe mișcarea camerei cu mouse-ul. Opțiunea de mișcare redusă lasă doar schimbarea de lumină și sunet.

[Cum au fost reglați adversarii](Atelier/Balans/Strategii.md)

[Vezi animațiile în joc](Preview/Bolta/Miscare.mp4). Clipul începe la bar, trece la duel la 0:20 și arată cele opt mișcări de victorie de la 0:27. Am declanșat gesturile pe rând în Godot și am oprit muzica pentru înregistrare, ca să se audă efectele.

**Mița** doarme lângă vatră. [Se plimbă singură](Preview/Bolta/Plimbare.jpg) la parter și se sperie dacă alergi spre ea. Apropie-te la pas, privește-o de la cel mult doi metri și apasă **E** sau clic stânga când apare „Mângâie Mița”. [Se alintă și toarce](Preview/Bolta/Alint.jpg). Poți întrerupe gestul cu **Esc**. La fiecare plecare alege între nouă locuri după distanța față de tine, ultimele opriri și timpul petrecut departe de vatră.

**În han**, urmărește-l pe [Purcar la bar](Preview/Bolta/Lustru.jpg), pe [Nicu și Cipri la masă](Preview/Bolta/Prieteni.jpg) și pe lăutari în timp ce cântă. Perdelele se mișcă în curent. Când deschizi ușa beciului se ridică praful.

**La duel** poți vedea [fenta](Preview/Bolta/Fenta.jpg), bătăile cu degetele și [gesturile de emoție](Preview/Bolta/Frunte.jpg). Sub 10% rezistență rămasă, auzi pulsul, mâna tremură și ritmul duelului scade. Fiecare adversar încheie victoria altfel. [Vezi finalul lui Petruț](Preview/Bolta/Fin5.jpg).

**La beție mare** poți să te împiedici și să scapi cărțile. La o clipire se schimbă expresiile celor din jur. Patru dintre tablouri te urmăresc cu privirea. Un adversar amețit poate rata ceașca la prima încercare. [Detalii despre animații și trasee](Blender/briefs/Gesturi.md).

[Vezi gesturile, tarotul și cele opt puteri](Preview/Bolta/Gesturi.mp4). Poți încerca fiecare adversar din **F7**. La ciocnitul din duel se văd doar ceștile.

**Setări → Discord Rich Presence** este activat implicit pe Windows. Cu Discord desktop deschis, profilul arată activitatea curentă, durata sesiunii și, în campanie, ziua și nivelul. Poți opri afișarea din [pagina de setări](Preview/Bolta/SetariRO.jpg). Jocul merge și fără Discord.

Pentru un export Windows, copiază [Han/Discord/Prezenta.exe](Han/Discord/Prezenta.exe) lângă executabilul jocului, păstrând subfolderele `Han/Discord`. Comanda de compilare se află în [sursa adaptorului local](Atelier/Bolta/discord_transport.c). La pornirea prin Godot sau Porneste.cmd, adaptorul este deja în proiect.

[De la bar la duelul din C1](Preview/Vise/Laborator.mp4) · [Cele zece scene din arhivă](Preview/Balans/Finaluri.mp4) · [Livada 3D](Preview/Balans/Livada.mp4) · [Albumul Din iarnă în livadă](Preview/Muzica/Livada/Album.html)

- **Răzvan joacă șah la parter**, la fereastra de lângă intrare. Privește tabla și apasă **E** sau clic. Mai poți folosi **Esc → Șah, bar și probe → La Răzvan**. La masă apeși pe piesa albă și apoi pe destinație. Alegi promovarea dacă ajungi cu un pion la capăt. Cu **Spațiu** te uiți la Răzvan. Poți vedea cele trei reacții din **La Răzvan → Scene cu Răzvan**. Analiza mutărilor poate marca un sacrificiu bun cu *Brilliant*.
- Partida începe la **Maestru**. La antrenament alegi una dintre șase trepte. După mutare, doar cel care a mutat bea gin roz cu o picătură de Bora și primește **+9%**. La fiecare trei mutări proprii Răzvan coboară o treaptă. Indicatorul de șah trece de 100%. La 81% începe brownout, iar la 126% apare primul blackout. După încă cinci pahare se repetă. Contoarele sunt separate de duelul de Pălmuța. Elo din șah este o estimare internă.
- **vr** te așteaptă la etaj, pe hol. Îl poți găsi și din jurnal. În *Banii din pod* combini valori egale până la 128. În *Firul de mătase* treci o singură dată prin fiecare căsuță, în ordinea punctelor numerotate. În *Scoarța bunicii* fiecare dreptunghi are un singur număr care îi dă aria. Câștigi pe rând +15 rezistență, un sfert de secundă în plus la palmă și −4 la ceștile cu alcool. Când ai toate cele trei file, alege **Deschid livada**. Ai două încercări pe tură, câte 20 de secunde, cu configurații noi.
- După victoria cu Matei, caută-l lângă Purcar, la bar. **E** sau **clic** pe [televizor](Preview/Balans/tv-bar.jpg) apropie camera. Repetă pentru ecranul mare. **← / →** ori **1, 2, 3** schimbă între *purcar tv*, *fail tv* și *colinde tv*. **Spațiu** pune pauză, **R** reia clipul, **Esc** te ridică.
- **F7** din meniu sau din han deschide [alegerea zilei](Preview/Bolta/F7EN.jpg). Apasă pe portret ori pe **1–5**. Poți juca duelul și explora hanul. După duel sau după ce te ridici, alege **F7 → Încheie proba** pentru a reveni la partida ta. **F7 → Tab** deschide sala C1. Alege **1** pentru căutare și luptă, **2** pentru luptă directă, **3** pentru cursa bonus, **4** pentru urmărirea cu mașina sau **5** pentru Someș Kayak Racing. Probele din F7 nu schimbă salvarea. Pentru dueluri libere, **Q W E R** aleg Matei, Robi, Nicu și Cipri, iar **A S D F** aleg Bora, Petruț, Purcar și Mocan. Poți schimba adversarul cu **F7**.
- **F7 → [Finaluri](Preview/Finaluri/F7.jpg) · G** deschide probele chiar și pe o salvare nouă. **1** te duce la bar cu 100 de lei, **2** îți permite să-l provoci pe Purcar, **3** te pune în fața celulei cu cheia în buzunar, iar **4** te duce la Petruț în cramă. **5** și **6** pornesc direct filmele I și II. Revino cu **F7** și alege **Încheie proba**. Banii, poziția și progresul se restaurează, iar filmele rămân de descoperit în campanie.
- **F8** deschide cele două finaluri descoperite în campanie și arhiva de scene. **F9** deschide cele 12 efecte de băutură. În han pornești cu procentele tale curente. **Enter** pornește proba de mers. Probele lasă salvarea intactă.
- **Galerie și probe → Coloana sonoră** are 65 de piese și redare aleatorie. La oferta de duel începe tema adversarului. Când accepți, piesa continuă. [Albumul Serii](Preview/Seri/Album.html) include și cele trei jocuri de dans de la lăutari.

## Barul și sala C1

- La bar, schimbă pagina cu săgețile, alege cel mult trei băuturi și confirmă cu **Enter**. Ține apăsat butonul drept pentru a privi spre Purcar. Fiecare comandă plătită are o singură șansă de **15%** să te trimită în C1.
- În [laborator](Preview/Vise/Ansamblu.jpg) te deplasezi cu **WASD**, alergi cu **Shift**, te uiți în spate cu **C** și sari cu **Spațiu**. Verifică între trei și șase calculatoare diferite cu **E** sau clic. Dacă Matei te prinde, păstrezi căutările. Calculatoarele 27–29 sunt [în spate](Preview/Vise/Spate.jpg).
- În [luptă](Preview/Vise/PunteC1.jpg) îl controlezi pe Purcar. Apasă **Spațiu** pentru start și săritură, încă o dată pentru saltul dublu. **A/D** te mișcă, **S** coboară prin platformă și **Shift** e eschivă. **J** sau clic stânga dă pumn, **K** sau clic dreapta dă palmă. Încearcă **W + K** pentru upercut și **S + K** în aer pentru plonjon. **Tab** arată comenzile.
- Aveți câte două vieți. La ambele rezultate te trezești la bar. Dacă pierzi lupta, se scad **10 lei** sau cât mai ai dacă ai mai puțin. Ziua, seria și deblocările rămân intacte. În F7 poți testa și penalizarea, apoi poți încheia proba fără să pierzi bani din salvare.

## Drumul lui Ian

[Vezi înregistrarea din joc](Preview/Han/Drumul-lui-Ian.mp4) sau [vezi traseul în imagini](Preview/Han/Urmare.png). Ține deoparte 6 lei pentru ofertă și apă.

1. Vorbește cu **Purcar la bar**, în spatele mesei principale. Alege **Oferta zilei** și cumpără trei shoturi de **Țuică cu picătura lui Bora**, câte 1 leu. La primul vine Bora. Fiecare shot adaugă efectele sale peste băuturile anterioare. Al treilea adaugă și Oglinzi de absint.
2. Coboară în beci și stai cu fața spre lăutari. Apasă **E** la cheia de aramă de pe stâlpul din stânga scenei.
3. Urcă la etaj și intră într-o cameră. Avansează un pas întreg, întoarce-te la ușă, apasă **E**, alege **Mă încui cu cheia** și confirmă. Camera 2 cere mai întâi Cheia Avariției. Dacă nu te-ai hotărât, camera 6 e o alegere simplă.
4. Camera rămâne zălog până pierzi seria. Îți păstrezi ce ai cumpărat deja. **Verifică obiectele și tabloul înainte să te încui.** În camera 1 există și o cale spre un obiect necesar pentru un duel secret.
5. Intră în baia acelei camere. Apasă **E** la ușa băii și **E** la geam, apoi **Sar pe geam**. În camera 1 geamul e pe stânga. La celelalte e în față. În jurnal, **Esc** îți arată următorul pas.
6. Ține **W**, întoarce privirea cu mouse-ul și taie curbele cu **A/D**. Ține **C** pentru a privi în spate. Nicu și Petruț te urmăresc cu mașina. Cât timp Petruț e în temniță, Robi îi ține locul. Dacă te prind sau apeși **Esc**, poți încerca iar de la geam. Seria rămâne întreagă.
7. La casa **21**, ridică sticla de pe prag cu **E** sau clic. Mașina te duce înapoi la han. Cere-i lui Purcar **Carafa de apă** de **3 lei**. Artesia îți limpezește privirea. Sticla și cartea ei, **Restul, vă rog**, sunt disponibile pentru seria curentă.

## La masă

În fiecare zi te așteaptă altcineva la masa principală. **Matei Ciorbaru → Robi → Nicu → St. Prinț Moghior Cipri → Bogdan Bora**. Ceilalți își schimbă locurile la mesele laterale. Câștigă cinci dueluri la rând. O probă cu o singură ceașcă te lasă să exersezi fără miză.

[Cipri stă cu Nicu](Preview/Vise/CipriMasa0.jpg) și vorbește doar maghiară. În ziua a patra joci cu el. Sticla Aqua rămâne lângă el ca decor. Ceștile folosesc țuica obișnuită. După victorie găsești [plosca mestervadász](Preview/Vise/Mestervadasz.jpg) la bar și în oferta pentru duel. La nivelul I, [două cărți Mestervadász](Preview/Vise/Dublu.jpg) dau împreună scut 10 și +8 rivalului, separat de ce a băut. La următoarea mână aceste bonusuri revin la zero.

După ce îi învingi, caută-l pe [Robi cu Lupu](Preview/Vise/Robi.jpg) în camera 7, lângă tabloul cu Veneția, și pe [Nicu](Preview/Vise/Nicu.jpg) în cada din baia beciului. Le poți cere mărturiile acolo.

- **F** sau clic pe pachet pune o carte când e rândul tău. **Spațiu** sau clic pe mijloc pune palma la două valori identice alăturate ori cu o singură carte între ele. Dacă amândoi ratați combinația, partida continuă.
- Verifică sticlele, apa, miza și regula înainte să bați palma. Poți plăti o schimbare a ofertei. După acceptare ceștile se amestecă. Ai între 3 și 6 cești. Limita e **15**. Provocările cu dublu, +5 sau +9 se opresc la **30**. Doar acceptarea uneia dintre *Prima ninsoare*, *Fântâna seacă* și *Foc și apă* pune o singură Artesia pe masă. În misiunea lui Ian poți cere separat apă la bar.
- Purcar împarte alternativ toate cele 52 de cărți. **A, J, Q, K** cer **1, 2, 3, 4** răspunsuri. O figură nouă schimbă imediat rolurile. Dacă nu o acoperi, adversarul ia teancul în ordinea jucată, sub pachet. La **7–A–7** poți da palmă înainte de adjudecare, exceptând provocarea *Fără hamburger*. Cu toate 52 în posesie, câștigătorul primește două mâini exclusive de tarot, apoi prima carte la reîmpărțire.
- În prima zi pornești cu **21/80**, iar Matei cu **9/60**. După primele patru victorii, caută un pat la etaj și dormi ca să înceapă ziua următoare. Amețeala se păstrează până dormi. Poți alege și drumul la camera 1 din jurnal. Cere mărturii de la Matei, Robi, Nicu și Bora. **J → Firul roșu** arată ce ai aflat despre Mara.
- Doar câștigătorul palmei poate folosi tarot și alege primul. Clic pe carte o mărește. O carte cu țintă se aplică separat de alegerea băuturii. **Esc** te întoarce la cărți când ai o țintă selectată. Etichetele urmăresc farfurioarele. La patru, cinci sau șase cești, numerotarea [începe din rândul din spate](Preview/Bolta/SaseAmestec.jpg). Alege cu clic pe ceașcă, pe număr sau cu **1–6**. Poți schimba alegerea cu **Esc** înainte de confirmare.
- Dacă adversarul alege primul, își păstrează ceașca până o alegi și tu pe a ta. Apasă **Ciocnim!** ca să ridicați ceștile. [Vă priviți, ciocniți și beți](Preview/Bolta/Noroc.mp4). Punctele băuturilor se aplică după ciocnit. Dacă ați ajuns amândoi la limită, ultima palmă decide.
- **Pentru doi** cere cel puțin trei cești disponibile. Dacă o joacă rivalul, el își rezervă una și tu [alegi două cești diferite](Preview/Bolta/PentruDoi.jpg). **Esc** te lasă să refaci alegerea. La [Ciocnim!](Preview/Bolta/DouaCesti.jpg) bei în ordinea aleasă. Apa scade punctele pe care le ai în acel moment. Bonusul pentru palmă se aplică o singură dată, la prima băutură alcoolică. Dacă joci tu cartea, rivalul bea două. [Rezumatul](Preview/Bolta/DubluRezultat.jpg) arată separat punctele fiecărei cești și cărțile primite.
- **[Schimbul de tură](Preview/Bolta/SchimbTura.jpg)** îi impune celuilalt o ceașcă. **Dopul** blochează atacul și tarotul la următoarea palmă pierdută, indiferent cine l-a jucat.
- Începi fiecare duel cu **0 cărți**. O băutură alcoolică îți aduce o carte dacă duelul continuă. Țuica, Vișinata și Vodca dau în 70% din cazuri cartea proprie, în rest o altă carte de bază. O băutură specială deblocată dă cartea ei. Apa Artesia apare în provocări și nu dă tarot. La o mână plină poți vinde cartea nouă sau înlocui una veche. Primești 3, 5, 8 sau 12 lei după rangul cărții vândute.
- Cărțile care scad alcoolemia pot reduce rezistența până la finalul duelului. Vezi costul și pragul minim pe fiecare carte. De exemplu, Carafa de rang I te duce de la **60/80** la **40/72**. Apa nu adaugă această datorie. Dopul protejează următoarea palmă pierdută în același duel.
- Lada din dreapta barului mărește mâna de la **2 la 6** pentru 20, 35, 55 și 80 de lei. Îmbunătățești cărțile la rangurile II, III și IV cu 16, 34 și 60 de lei. Poți deține toate cele **10 păcate** simultan. Fiecare are trei ranguri. Când cumperi sau întărești un păcat, bei din ceașca verde.
- Tablourile vând păcate și talente. În camerele **1 și 5** cumperi câte 3 puncte de rezistență pentru bar și dueluri, în **2 și 6** reflexe, în **3 și 7** premii mai mari, în **4 și 8** reduceri la schimbarea ofertei. Primele trei trepte costă 14, 27 și 42 de lei. Rezistența poate crește în continuare, fără plafon.
- **Limpezime** reduce amețeala, inclusiv balansul cărților și mersul strâmb. Apasă **E** la [Floarea-soarelui din cramă](Preview/Bolta/TablouBeci.jpg) și la [vaza cu trandafiri din camera 6](Preview/Bolta/VazaCamera6.jpg). Fiecare costă 18 lei și reduce amețeala cu 10%. Cu ambele, [la 99/100 ai 79,2% amețeală](Preview/Bolta/BarLimpezime.jpg). Pe ușor păstrezi ambele cumpărături după înfrângere. Pe greu și la Ian le pierzi odată cu celelalte talente.
- Pe **Ușor**, pierzi duelul și rămâi în aceeași zi cu progresul păstrat. Victoria la Pălmuța îți crește rezistența maximă cu 3, inclusiv în revanșe, fără plafon. Pe **Greu** și **Ian**, după pierderea seriei apasă **E** la lavoarul din baia beciului și alege să te speli. Revii în ziua 1 cu nivelul, banii, filele lui vr și progresul de șah. Revanșele din registru și duelurile cu Mocan păstrează seria.


## Prin han

Cu **WASD** mergi, cu **Shift** alergi și cu **E** sau clic interacționezi. Pentru o ușă deschisă poți viza mânerul sau golul ușii. Fă un pas în spate dacă te afli chiar în prag. **J** și **Esc** deschid jurnalul în explorare. **M** comută muzica.

Când te apropii și apeși **E** sau clic, vorbești doar cu persoana aleasă. O replică nouă apare la clic, **Spațiu** ori **Mai departe**. Poți încheia cu **Esc**. La prima comandă din oferta lui Purcar, Bora intră intenționat în scenă.

B&G, Luca și Guzu, cântă în beci. Poți plăti câte 5 lei pentru dedicații la nouă personaje. La **Alte cântece** sunt unsprezece piese din partea casei. Alege **Jocuri de dans** pentru *Brâul de la miezul nopții*, *Pe loc, la felinar* sau *Bătuta din cramă*. [Albumul Noaptea](Preview/Muzica/Noaptea/Album.html) rămâne disponibil.

La [bar](Preview/Bolta/DupaOferta.jpg) vezi cât ai din fiecare efect și cât adaugă comanda. Toate cele 12 pot ajunge simultan la 100%. Oferta zilei se adună și la intensitatea totală, până la limita afișată. Îți păstrezi efectele pe drum, [în pădure](Preview/Bolta/PadureOferta.jpg) și la întoarcere. **A** la bar înseamnă un pahar de [Artesia](Preview/Bolta/OfertaApa.jpg). Acesta scade toate efectele active și păstrează progresul la ofertă. Somnul sau carafa de la sfârșitul drumului lui Ian le șterg.

În [Setări](Preview/Bolta/Configurare.jpg) poți alege română sau engleză pentru interfață. **Mișcare** reglează balansul camerei. **Efecte băuturi** reglează separat intensitatea filtrelor între 0 și 200%. La valoarea implicită de 200%, un efect de 50% are intensitate dublă. Cărțile se leagănă și încep să se vadă dublu. Cu cât bei mai mult, cu atât deviezi mai mult când mergi, chiar și cu balansul camerei oprit. Când nu apeși tastele de mers, rămâi pe loc.

În **Testează amețeala** folosește **A/D** pentru a selecta un efect, **W/S** pentru intensitate, **C** pentru toate la 100%, **R** pentru resetare și **Tab** pentru tot ecranul. **F8** din meniu sau din explorare arată finalurile deblocate în salvarea activă și cele zece scene din arhivă. Previzualizarea nu acordă recompense și nu afectează salvarea. **Spațiu** sare peste film și **Esc** oprește proiecția.

<details>
<summary>Cele două finaluri și cheia lui Petruț</summary>

**Drumul spre casă.** Câștigă duelurile cu Matei, Robi, Nicu, Cipri și Bora, în această ordine. Dormi între zile. Fiecare datorie reprezintă 20 de lei din câștigul tău. Păstrează 100 de lei. După Bora, la bar, alege **Biletul și provocarea lui Purcar → Dau cei 100 de lei**. Pleacă imediat sau păstrează biletul și folosește-l la poartă.

**Al doilea final.** În timpul urmăririi cu mașina sunt două deschideri cu panglici albastre în gardul din stânga. Apropie-te de ele și apasă **Spațiu**. Parcurge ambele trasee, în orice ordine.

- **Primul gard** duce în pădure. Adu-l pe Cipri până la intrarea din spate a hanului ca să poți juca împotriva lui Mocan.
- **Al doilea gard** duce la standul **Someș Kayak Racing**. Apasă **E** pentru înscriere. Vâslești automat. Folosește **A/D** sau **←/→** pentru a ocoli stâncile și buștenii. Dacă te blochezi, vâslește în lateral până când caiacul se desprinde. Treci linia de sosire pe orice loc pentru a afla povestea lui Mocan și a putea vorbi cu Petruț prin vizeta temniței.

Dacă ai luat deja sticla lui Ian, ajungi la ponton pe la poartă sau pe la geam. Pentru pădure, revino la poartă după Bora.

Învinge-l pe Mocan la Pălmuța în camera 8. Dă-i mat lui Răzvan la parter pe orice treaptă de șah. La bar, alege **Biletul și provocarea lui Purcar → Îl provoc pe Purcar**. Dacă îl bați, primești cheia cu ochi. Descuie gratiile de la etaj din dreptul camerei 1 și întinde-i cheia lui Petruț. Îl găsești apoi lângă raftul cu sticle rare din cramă. Învinge-l și pleacă cu biletul lui. Autobuzul urmează același drum, apoi te trezești la Cluj, pe malul Someșului Mic, sub Cetățuie.

În ambele finaluri [urci în autobuz](Preview/Finaluri/Urcarea.jpg) și adormi. După [indicatorul de intrare în Cluj](Preview/Finaluri/Indicator-Cluj.jpg), autobuzul intră în fața unui taxi și are loc accidentul. Cu biletul lui Purcar, la înmormântare nu vine nimeni și povestea se încheie acolo. Cu biletul lui Petruț, prietenii sunt prezenți. Apoi te trezești pe malul Someșului, vezi [Cetățuia în zori](Preview/Finaluri/Cetatuie.jpg) și adormi din nou. Poți încerca finalurile cu **F7 → G → 5** sau **6**.

Pe **Calitate**, geamul prinde chiciură, iar la Cluj se văd arcadele, mansardele, curtea interioară și pasarela dintre clădirile vitrate. Deasupra apei plutesc fuioare de ceață. Peisajul e o interpretare liberă a locului. **Echilibrat** și **Performanță** păstrează traseul camerei și reperele principale, cu mai puține detalii.

Poți obține ambele finaluri pe aceeași salvare. După film, alege **Înapoi în han**. Dacă ai ambele bilete, la poartă alegi cu care pleci. Biletul lui Petruț se câștigă prin duel, gratuit. Punga și registrul rămân secrete opționale.

</details>

## Materiale și verificări

- [Șah în Blender](Blender/Sah.blend), [televizor în Blender](Blender/Dor.blend), [sala C1 în Blender](Blender/Laborator.blend) și [livada procedurală în Godot](Han/File/primavara.gd). Vezi [meniul](Preview/Vise/Carte.jpg), [masa de joc](Preview/Vise/Cipri.jpg), [șahul](Preview/Vise/Sah.jpg), [analiza](Preview/Vise/Brilliant.jpg) și [B&G](Preview/Balans/taraf.jpg).
- [Raportul testelor](Atelier/Balans/Rezultate.md). Clipul din C1 folosește intrări simulate și o căutare reproductibilă. [Filmul anterior](Preview/Balans/Povesti.mp4) aranjează intenționat exemplul **7–A–7**. În joc se amestecă normal.
- Pentru duelul de platforme am consultat [GoPe](https://github.com/MrZak-dev/GoPe) și [HopSmash](https://hoplobby.com/games/hopsmash). [Studiul luminii în Godot](Preview/Vise/Lumina.html) compară variante randate în aceeași scenă.

- [Hanul în Blender](Blender/Hanul-lui-Purcar.blend), [ulița și mașina](Blender/Fuga.blend), [sticlele](Blender/Portrete/Pivnita-Noua.blend), [colecția randată](Blender/Portrete/Randari/Colectie.png) și [Ian](Blender/Portrete/Randari/Ian.png).
- Capturi din Godot pentru [parter și grajd](Preview/Han/Parter.png), [etaj și beci](Preview/Han/Caturi.png), [discuții](Preview/Han/Discutii.png), [duel](Preview/Han/Joc.png) și [efecte](Preview/Han/Efecte.png).
- Modelele de mediu sunt 3D. Personajele folosesc planșe 2D animate. [Interfața](Han/Interfata.tscn) și [scena principală](main.tscn) rămân editabile.
- Pentru arhitectură și obiecte am consultat [ghidul Muzeului ASTRA](https://muzeulastra.ro/wp-content/uploads/2024/05/ghid-Muzeul-ASTRA.pdf#page=88) și [un exemplu de cazan](https://www.fabricadetuica.ro/cumpara/cazan-tuica-60-litri-cu-amestecator-evacuare-laterala-robinet-204). [Lista lucrărilor de la The Met](Blender/Galerie/Surse.txt) include linkul către fiecare fișă.
- Am consultat secvențe din înregistrarea de referință, [ghidul provocărilor](https://allthings.how/drunken-goddess-reflux-beginners-guide/) și [discuția de pe Steam](https://steamcommunity.com/app/4150720/discussions/0/564801369037611572/). Prețurile, probabilitățile, personajele și regulile din acest ghid sunt cele ale Pălmuței.
- Testele locale din [Atelier](Atelier) folosesc salvări separate. Se pot rula cu Godot din rădăcina proiectului, de exemplu `godot --headless --path . --script res://Atelier/treceri.gd --fixed-fps 60`. Mai există `locuri.gd`, `campanie.gd`, `inspect.gd`, `partida.gd`, `upgrade.gd`, `ian.gd` și `ulita.gd`. Clipul lui Ian e o înregistrare în joc cu mișcarea controlată prin test.
