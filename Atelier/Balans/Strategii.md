# Ce ține minte hanul

[Simulatorul interactiv](../../Preview/Bolta/Strategie.html) are câte un profil pentru toți cei opt adversari. Secțiunea **Antrenamentul** compară același lot de mâini cu fente adaptive și cu o probabilitate fixă de fentă.

## Cum se adaptează

[Memoria](../../Han/AI/memorie.gd) primește apăsările valide ale jucătorului din `strike`. O palmă corectă de cel mult 320 ms adaugă 1 la suma vitezei. Una de 640 ms sau mai lentă adaugă 0. Între cele două praguri scorul este liniar. O victorie automată sau timpul rivalului nu intră în această medie. O fentă observată cel puțin 120 ms se numără o dată. O apăsare greșită în intervalul 120–650 ms, înainte de cartea următoare, contează drept reacție la fentă.

La întâlnire, memoria proprie pornește cu 60% din observațiile anterioare. Cele noi se adaugă la valoarea rămasă. Rezumatul hanului păstrează numai suma vitezelor și numărul palmelor corecte observate. Nu folosește din nou estimările altor personaje.

- H = (2 + suma vitezelor din han) / (4 + numărul de palme din han)
- F = (4 × (0,5 + 0,3 × (H − 0,5)) + suma proprie a vitezelor) / (4 + numărul propriu de palme)
- G = (1 + reacții la fente) / (4 + fente observate)
- P = baza rivalului + 0,30 × (F − 0,5) + 0,12 × (G − 0,25), limitat la intervalul 4–36%

Se decide o singură dată pe carte. O fentă este permisă începând de la a doua carte, numai dacă nu există o palmă validă, o greșeală programată a adversarului ori o adjudecare în curs. Fentele au propriul generator aleator și sunt separate prin cel puțin șase secunde în același duel. [Adversarul](../../Han/AI/jucator.gd) modifică și pauzele la întoarceri, atenția la tipare sau prioritățile dintre cărțile de tarot pe care le-a câștigat. Limitele minime de reacție din joc rămân valabile.

## Cum se reproduce comparația

Din directorul proiectului, cu Godot 4.7.2 disponibil în PATH, rulează `godot --headless --path . --script res://Atelier/Balans/strategii.gd`. [Scriptul](strategii.gd) scrie [raportul](strategii.json). Nu încarcă partida jucătorului. Pagina HTML conține o copie a celor 80 de rânduri din câmpul `confirmation.rows` pentru deschidere directă de pe disc.

1. Se generează trasee de cărți cu regulile din joc. Aceleași evenimente publice sunt refolosite între variante, ca o greșeală să nu schimbe cărțile norocoase ale mâinii următoare.
2. Fiecare combinație de rival, dificultate și stil primește 12 serii de câte zece mâini la antrenament. Cele mai bune opt variante din 108 trec prin patru serii de validare. Urmează patru serii de test cu semințe distincte.
3. Alte 64 de serii pe combinație verifică politica folosită în joc. Câte 51.200 de mâini simulate pentru fiecare politică, 640 pentru fiecare combinație. Antrenamentul, validarea, testul, comparațiile și confirmarea au însumat 1.184.000 de evaluări de mâini, cu reutilizarea pachetelor între politici.

În lotul de confirmare diferența medie absolută între ratele de victorie a fost 0,69 puncte procentuale. Cea mai mare diferență a fost 3,91. Diferența dintre ratele de fentă pentru stilul rapid atent și stilul prudent a fost 14,2 puncte procentuale.

Comparația izolează adaptarea fentelor cu timpi și reacții sintetice. Se oprește la prima ocazie de palmă ori la adjudecare. Nu estimează rata de victorie a oamenilor în dueluri complete. Măsurarea efectelor tarotului, a băuturilor și a comportamentului uman necesită partide complete. [Probele în scena Godot](../Bolta/prietenie.gd) verifică separat memoria, salvarea, F7, deplasarea Miței, darurile, mesele, pragurile și lichidul.
