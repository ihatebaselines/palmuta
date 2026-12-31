# Pălmuța · Atelier de artă

**Purcar v2** este reperul pentru chip, ceasul de aur, bandajul roșu și pandantiv. Acest pachet acoperă grafica și o probă de animație, înainte de implementarea regulilor și a interfeței.

## Vizionare

- Deschide [animația scurtă](Preview/Purcar.gif) pentru toate cele opt gesturi. [Planșa actorului](Preview/Actor.png) arată portretul și cele opt secvențe. Unele poziții schimbă ușor proporțiile corpului sau accesoriile, mai ales când mâna trece prin fața pieptului.
- În Godot 4.7.2 importă [project.godot](project.godot). La prima deschidere așteaptă importul texturilor. F5 rulează animațiile pe fundal simplu. Deschide [Decor/Duel.tscn](Decor/Duel.tscn) și apasă F6 pentru probă la masa de joc. Selectează nodul Purcar și deschide SpriteFrames pentru a regla cadrele.
- În [Blender 5.2](Blender/Hanul-Ancutei.blend), reperele 1, 61 și 121 de pe axa timpului selectează unghiul de duel, planul de detaliu al cărților și vederea dinspre intrare. Portretul 2D stă orientat către cameră. Animațiile individuale ale personajului sunt în Godot.

## Purcar

[Portretul aprobat](Purcar/00-Purcar-v2.png) și cele opt planșe cu transparență au 1254 × 1254 px. Fiecare planșă se împarte în 2 coloane și 2 rânduri de câte 627 px. Se citesc de la stânga la dreapta, întâi sus, apoi jos. [Miscari.tres](Purcar/Miscari.tres) folosește AtlasTexture și margini transparente pentru alinierea bazei. [Atlas.json](Preview/Atlas.json) conține regiunile, deplasările pe o suprafață de 704 × 704 și timpii în milisecunde. Nu este necesară decuparea manuală.

| Clip | Durată | Gest |
|---|---:|---|
| asteptare | 2,03 s | Pauză, privire laterală și clipit |
| palma | 0,61 s | Pregătire, braț ridicat, contact în cadrul 3, revenire |
| ceasca | 0,86 s | Privește, ridică, bea, reacționează |
| ras | 0,84 s | Râde și arată spre jucător |
| nervi | 0,79 s | Își strânge pumnii și lovește masa |
| tarot | 0,86 s | Desface mâna de cărți și prezintă una |
| ultima | 1,30 s | Își unește mâinile și i se luminează ochii |
| ametit | 1,04 s | Se clatină și cade pe brațe |

[Purcar.tscn](Purcar/Purcar.tscn) este un AnimatedSprite3D cu rotație către cameră pe axa verticală. Numai așteptarea și montajul „demonstratie” se repetă. Celelalte șapte acțiuni se opresc la ultima poză. Scenele de probă rulează montajul. Aceste fișiere sunt resurse native, fără scripturi în scene.

## Cărți

[22 de taroturi și verso](Preview/Tarot.png) sunt în Tarot, fiecare în PNG de 1024 × 1536. Numele de fișier începe cu identificatorul ilustrației. [52 de cărți de joc și verso](Preview/Carti.png) sunt în Joc la 630 × 880 px. Pentru fiecare suită se păstrează aceleași portrete de curte. Valetul folosește Gemenii, dama este Cititoarea în zaț, regele este Chelnerul. Pe masă sunt un 7 de pică, un as de cupă și un 7 de caro, o combinație de tip hamburger.

## Hanul Ancuței

Denumire de lucru pentru un han imaginar. [Direcția vizuală și reperele](Blender/Directie.md) descriu construcția. Sursa Blender păstrează obiectele și materialele procedurale, cu cele nouă texturi împachetate. [Exportul GLB](Decor/Hanul-Ancutei.glb) reunește decorul în 12 grupuri de geometrie și păstrează fiecare ceașcă separat. Texturile cărților sunt incluse. Granulația procedurală a lemnului, lumina și umbrele diferă în Godot, unde am folosit culorile de bază și lumini proprii. Pozițiile celor trei camere se pot verifica în scenă.

## Surse

Am creat portretul, planșele și taroturile cu ImageGen, folosind fotografiile furnizate și portretul v2 drept referințe. Instrucțiunile sunt în [Purcar](Atelier/Purcar-prompts.md) și [Tarot](Atelier/Tarot-prompts.md). În Atelier sunt și sursele de tipar și de montaj. Dacă refaci tiparul, ai nevoie de Node, dependențele din package-lock.json și fontul Georgia pe Windows. Deschide fișierul .blend pentru editarea directă a decorului. Scriptul build.py este sursa de construcție a scenei și suprascrie modelul și exportul la regenerare. Păstrează o copie a modificărilor înainte de orice regenerare.