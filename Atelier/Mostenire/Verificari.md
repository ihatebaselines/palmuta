# Moștenirea Hanului · verificări

Am folosit Godot 4.7.2 și profiluri temporare. Interfața a fost verificată la 1280 × 720, în modul de compatibilitate. [Album](album.jpg) · [Rang IV](alegere.jpg) · [Registru](registru.jpg) · [Malibu](malibu.jpg) · [SpecialBora](bora.jpg)

## Cum am verificat jocul

- [probe.gd](probe.gd) încarcă scena principală, trece prin fiecare dintre cele 155 de variante, cele opt locuri ale adversarilor, efectele și resursele, verifică încărcarea unor salvări, blocarea alegerii la IV și păstrarea unei singure instanțe pentru fiecare dintre cele opt modele noi. [Rezultat](update-probe.txt)
- [interactiuni.gd](interactiuni.gd) verifică selecția și anularea țintelor, Manuscrisul, Licuriciul, Ospățul, combinația Picătura plus Schimbul de tură, vânzarea unei cărți IV, comenzile, mizele, comorile și mesele de revanșă. [Rezultat](verif-interactiuni.txt)
- [Testele cărților](../Bolta/efecte_tarot.gd) urmăresc separat ce se întâmplă dacă alegi primul sau al doilea, inclusiv efectele combinate și dublările. [Testele colecției](../Bolta/colectie.gd) verifică și textele efectelor în română și engleză. [Testul de rezistență](../Balans/rezistenta.gd) include salvările lungi și modul Ușor.
- În consola Godot se pot rula cu motorul de joc și opțiunile `--headless --fixed-fps 30 --script res://Atelier/Mostenire/interactiuni.gd`, din directorul proiectului. Pentru capturile din probe.gd folosește `--rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 30` în loc de `--headless`.

## Progresie și dueluri

- [progres.gd](progres.gd) verifică lecția de la masa lui Matei, tastele realocate, alegerea ceștii, revenirea în jurnal, trecerea de la nivelul 4 la 6 într-un singur duel, pierderea pe Ușor și trezirea în beci pe Greu. [Rezultat](verif-progres.txt) · [Jurnal](Progres-jurnal.png) · [Sandviș](Progres-sandvis.png) · [Bilanț](Progres-victorie.png)
- [duel_iv.gd](duel_iv.gd) pornește pe scena de duel și activează automat cele 62 de ramuri prin comanda de joc a cărții. Am verificat vizual câte un cadru din fiecare activare. Pentru controlul manual al animației complete, al sunetului și al interacțiunii cu alte cărți mai trebuie jucate partide. [Rezultat](verif-iv.txt) · [1–16](RangIV-1.png) · [17–32](RangIV-2.png) · [33–48](RangIV-3.png) · [49–62](RangIV-4.png)
- [traseu_xp.gd](traseu_xp.gd) parcurge accelerat o campanie pe Ușor, de la autobuz la ambele finaluri. Automatizarea urmărește cărțile și dozele, joacă tarot, încasează contracte, cumpără îmbunătățiri din premii și reîncearcă duelurile pierdute. Verifică biletul, ambele înmormântări și malul Someșului. Folosește puncte de control pentru salvarea lui Mocan și deschiderea de șah. Se rulează cu `--headless --audio-driver Dummy --fixed-fps 8 --quit-after 44000 --script res://Atelier/Mostenire/traseu_xp.gd`. [Rezultat](verif-traseu.txt)

## Dueluri simulate

[simulare.gd](simulare.gd) folosește regulile de la masă, observațiile AI, sticlele deblocate și efectele de tarot. Eșantionează viteza reacțiilor din mâini jucate de AI cu semințe fixe. Fiecare celulă reprezintă 10.000 de dueluri, câte 1.250 cu fiecare dintre cei opt adversari. [Date pe adversari](dueluri-xp.csv) · [Rezultate](progres-model.txt)

| Dificultate | Fără investiții | Cu investiții și explorare |
|---|---:|---:|
| Ușor | 36,87% | 58,72% |
| Greu | 32,88% | 52,59% |
| Ian | 8,80% | 20,83% |

Procentele măsoară șansa de a câștiga un duel individual, cu pondere egală pe rival. Pentru fiecare rival modelul presupune că ai câștigat duelurile anterioare. Profilul de bază primește sticlele din victorii. Al doilea profil acceptă contracte și investește din bugetul disponibil în locuri în mână, primul talent de tablou, sticle și ranguri. Păstrează 100 lei după Bora și obține cele trei file înainte de Purcar. XP-ul și pragul pentru rangul IV se calculează cu regulile din campanie.

Fiecare încercare pornește cu o copie a aceluiași profil. Modelul simplifică alegerile, omite schimbarea ofertei și selecția manuală din Manuscris. Diferența măsoară efectul combinat al investițiilor și explorării. Merită urmărite dificultatea lui Ian și ultimele două lupte cu jucători reali.

## Venituri

[economie.gd](economie.gd) simulează 10.000 de campanii care încheie traseul lung cu toți cei nouă rivali. Include cele 1.050 de lei din primele victorii, un număr variabil de revanșe, contracte, comenzi, cărți vândute, premii de șah, daruri și secrete. Sunt venituri brute, fără cei 52 de lei inițiali, costuri, mize sau bonusuri de la talente și păcate.

[Rezultatul](update-economie.txt) arată o mediană de 1.398 lei. În 9.528 de campanii, veniturile s-au încadrat între 1.200 și 1.600 lei. Rangul III pentru toate cărțile costă 1.550 lei, iar IV pentru toate costă 3.410 lei. Fiecare carte are o singură ramură activă într-o serie.

## Performanță

[cadre.gd](cadre.gd) măsoară câte patru secunde de explorare în han după încălzire, la 1280 × 720, cu sincronizarea verticală oprită. [Testul pe RTX 3070](progres-fps.txt) a dat 157,9 FPS pe Performanță, 127,7 pe Echilibrat și 90,4 pe Calitate. Alte procese grafice erau active, deci este nevoie de o măsurătoare izolată înainte de lansare.
