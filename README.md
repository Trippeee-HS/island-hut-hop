# Island Hut Hop

Relaksująca gra budowlana 3D z klocków na Androida. Płyniesz od wyspy do wyspy i na każdej stawiasz coraz większą budowlę: od szałasu do miasta.

**Aktualna wersja: 0.27** (pełna gra: 10 wysp)

## Instalacja na telefonie z automatycznymi aktualizacjami (Obtainium)

1. Zainstaluj **Obtainium** z https://github.com/ImranR98/Obtainium/releases (plik `app-arm64-v8a-release.apk`) albo z F-Droid.
2. Otwórz Obtainium, dotknij **Add App** i wklej adres: `https://github.com/Trippeee-HS/island-hut-hop`
3. Dotknij **Add**, a potem **Install**.
   - Android poprosi o zgodę na instalowanie aplikacji z Obtainium. Zgódź się.
4. Gotowe. Gdy pojawi się nowa wersja, Obtainium ją pobierze i zainstaluje. W razie potrzeby pokaże powiadomienie z jednym przyciskiem.

**Bez Obtainium:** pobierz plik APK z zakładki **Releases** i zainstaluj go. Od wersji 0.04 gra sama sprawdza przy starcie, czy jest nowa wersja. Przycisk „Aktualizuj do …” pobiera ją i otwiera instalator, a Ty potwierdzasz jednym dotknięciem.

## Jak grać

- **Ruch:** dotknij dolnej części ekranu i przeciągnij palcem. Pojawi się joystick.
- **Zbieranie:** stań obok drzewa, skały lub krzaka i puść joystick. Postać sama zacznie pracować.
- **Budowa:** podejdź do placu budowy. Postać sama odda surowce, a klocki będą się pojawiać jeden po drugim.
- **Cel** jest zawsze widoczny w karcie pod górnym paskiem. Żółta strzałka pokazuje, dokąd iść.
- **Plecak** ma osobne miejsce na każdy surowiec. Paski u góry robią się żółte, a potem czerwone, gdy miejsce się kończy.
- **Ulepszenia** (lewy dolny róg): plecak, narzędzia, buty i płetwy.
- **Pływanie:** możesz pływać wokół wyspy. Płetwy zwiększają zasięg.
- **Łódź:** po ukończeniu szałasu łódź przy pomoście zostanie naprawiona. Wejdź na pomost i dotknij „Wypłyń!”.
- **Menu** (prawy górny róg):
  - zapis gry,
  - ustawienia (głośność dźwięków i muzyki, 30 lub 60 FPS),
  - nowa gra, z potwierdzeniem,
  - wyjście z gry.

## Uruchomienie na komputerze (Godot)

1. Pobierz **Godot 4** (4.3 lub nowszy, wersja Standard) z https://godotengine.org/download.
2. W Godot kliknij **Import** i wskaż plik `project.godot`.
3. Naciśnij **F5**. Na komputerze możesz sterować klawiszami WASD albo przeciągając myszką.

## Struktura projektu

| Plik | Co robi |
| --- | --- |
| `scripts/main.gd` | Świat (wyspa, woda, pomost, łódź, detale), pętla gry, ulepszenia, zapis, sprawdzanie nowej wersji |
| `scripts/hud.gd` | Interfejs: plecak, karta celu, komunikaty, ulepszenia, menu, ustawienia, ekran podróży |
| `scripts/build_site.gd` | Plac budowy: etapy szałasu, koszty i animacja klocków |
| `scripts/resource_node.gd` | Drzewo, skała lub krzak: wytrzymałość, odrastanie i pasek |
| `scripts/player.gd` | Postać z klocków: animacje, plecak, narzędzie, sylwetka za przeszkodami |
| `scripts/sfx.gd` | Dźwięki i muzyka |
| `scripts/joystick.gd` | Pływający joystick dotykowy |
| `scripts/voxel.gd` | Pomocnik do tworzenia klocków i materiałów |
| `sounds/` | Wygenerowane efekty dźwiękowe i pętla muzyczna |
| `apk/` | Gotowe pliki APK kolejnych wersji |

## Historia wersji

### 0.27
- Nowe modele z Blendera (niskopoligonowe, z wypalonym cieniowaniem otoczenia): dęby, omszałe dęby, brzozy, świerki (też ośnieżone), wierzby, sosny wygięte wiatrem, palmy, skały, granit, warstwowy piaskowiec i łupek, krzaki oraz łódka z kadłubem z desek i wydętym żaglem. Każdy gatunek ma kilka wariantów.
- Zaokrąglone (fazowane) krawędzie klocków budynków, postaci i przedmiotów – wygląd „zabawkowy”.
- Miękkie cienie w zakamarkach budynków: klocki ciemnieją tam, gdzie stykają się z sąsiadami.
- Skrypty do modeli i tekstur w katalogu tools/.

### 0.26
- Po ukończeniu gry wybór: „Zagraj ponownie – poziom N+1” albo „Wyjdź do menu”.
- Poziomy trudności: każdy kolejny to +50% kosztów budów (najwyżej ×3) i o 25% wolniejsze odrastanie dużych drzew i skał. Poziom widać na ekranie startowym i na ekranie końcowym.
- „Nowa gra” z menu zaczyna znów od poziomu 1.

### 0.25
- Po ukończeniu gry podpowiedź nie obiecuje już dalszego budowania (wszystko jest zbudowane).
- Woda: usunięty losowy szum błysków, który na telefonach rozsypywał się w białe paski; łagodne błyski na grzbietach fal i słabsze odbicie nieba.
- Rynek (wyspa 10) i dziedziniec karawanseraju (wyspa 9): bruk równo z ziemią, postać nie wchodzi już w posadzkę ani w fontannę.

### 0.24
- Trawa już nie mieni się w oczach: łagodniejsza tekstura, detal słabnie z odległości, a wzór na każdym klocku jest przesunięty (bez powtarzającej się kratki).

### 0.23
- Tekstury klocków w wysokiej rozdzielczości (512×512): trawa, ziemia (boki klocków z zieloną grzywką), kamień i bruk, piasek, drewno, liście, śnieg i lód, cegła.
- Delikatna obwódka krawędzi klocków – budynki i postacie są wyraźniejsze.
- Postacie: twarze z oczami, brwiami, nosem i ustami, włosy, dłonie, buty, pasek, szelki; mieszkańcy dostali ręce i buty.
- Przy gotowych budynkach stoją beczki, skrzynie, doniczki z kwiatami, worki, drewno na opał i latarenki (nocą świecą).
- Więcej drobiazgów na wyspach: kamyczki, koniczyna, krzaczki z jagodami, zwalone pnie z mchem, kępki grzybków, muszelki i wodorosty na plażach.
- Wygładzanie krawędzi (MSAA 4x) w jakości „Ładna”.
- Ostrzejsze cienie (większa mapa cieni, krótszy zasięg).

### 0.22
- Wyłączone rozmycie tła (efekt miniatury) – obraz jest ostry na całym ekranie.

### 0.21
- Duże odświeżenie grafiki: nowe niebo, łagodny bloom, cieniowanie wokselów, cienie chmur, kołysanie roślin na wietrze i efekt miniatury (rozmycie tła).
- Cykl dnia i nocy: wschody, zachody, nocą świecące okna, latarki i latarnia postaci, świetliki.
- Pogoda: przelotny deszcz na zielonych wyspach i poranna mgła.
- Woda: odbicie nieba i migoczące błyski słońca; piana przy pływaniu, chlapnięcie przy wejściu do wody, ślad za łodzią.
- Kurz spod stóp, motyle i ptaki krążące nad wyspą.
- Rysowane ikonki surowców zamiast kolorowych kwadratów.
- Ustawienia: jakość grafiki „Ładna” / „Szybka” (dla słabszych telefonów).
- Poprawki: drzewo nie rośnie już w rynku na wyspie 10; komunikat o płetwach nie pojawia się przy wydmach na wyspie 9.

### 0.20
- **Płynne przewijanie palcem** w oknach rejsu, ulepszeń, osiągnięć i plecaka.
  - Lista przesuwa się za palcem w każdym miejscu, także po przyciskach, a po puszczeniu jeszcze chwilę się toczy.
  - Krótkie dotknięcie wybiera wyspę lub ulepszenie, a przesuwanie niczego przypadkiem nie naciska.

### 0.19
- **Przewijane okno rejsu.** Lista 10 wysp przewija się palcem, a po otwarciu sama ustawia się na wyspie, na której stoisz. Przycisk „Zostań na wyspie” jest zawsze widoczny.
- **Przewijane okno ulepszeń.** Na niższych ekranach ostatnie ulepszenie nie jest już ucięte, a przycisk „Zamknij” zostaje na dole.
- Poprawka odporności wczytywania starszych zapisów.
- **Podpowiedź przy budowie: czego brakuje i skąd to wziąć.** Gdy podchodzisz do budowy bez potrzebnego surowca, pojawia się dymek, np. „Brakuje: Cegły (wyspa 5 · Rzeczne Mokradła), Drewno (zbierzesz na tej wyspie)”. Dla surowców ze stacji podaje miejsce („zrobisz przy cegielni”), a jeśli surowiec leży w skrzynce pomocnika, też to mówi.
- **Karawana na Złotych Wydmach omija budowle.** Chodzi wyznaczoną trasą: od oazy pod bramę karawanseraju, przed targ i z powrotem, omijając budynki, drzewa i skały.

### 0.18 – pełna gra: 10 wysp
- **Wyspa 9: Złote Wydmy.** Pustynia z wysokimi wydmami, zieloną oazą z palmami i kaktusami.
  - Do zbudowania są kolejno: studnia, targ z kolorowymi markizami, karawanseraj i pałac kupca.
  - Co kilka minut nadciąga **burza piaskowa**: żółta mgła, piasek leci poziomo, a postać idzie wolniej.
  - Wokół oazy krąży **karawana wielbłądów** z kupcem.
  - Po ukończeniu pałacu jego **złota kopuła błyszczy**, sypie iskrami i rzuca snop światła w niebo.
  - Po ukończeniu pałacu pojawia się Kupiec. Od tej chwili co piąty zebrany surowiec dostajesz podwójnie.
  - Nowe surowce: piaskowiec, złoto i klejnoty (twarde, 2 uderzenia).
- **Wyspa 10: Wyspa Koronna (finał).** Brukowane drogi i królewskie dęby.
  - Do zbudowania są kolejno: ratusz z wieżą zegarową, rynek z fontanną, sześć kamieniczek i pałac królewski ze złotą koroną.
  - Budowle wymagają **surowców z całej podróży**: cegieł, szkła, sztabek, płótna, pereł i złota. Karta celu podpowiada, z której wyspy je przywieźć, a kafelki tych surowców pojawiają się w pasku, gdy są potrzebne.
  - Nowy surowiec: marmur (twardy, 2 uderzenia).
  - **Wielki finał** po ukończeniu pałacu:
    - wszyscy mieszkańcy z wysp tańczą na rynku,
    - nad pałacem strzelają fajerwerki, a z nieba sypie się konfetti,
    - kamera pokazuje całe miasto,
    - na koniec pojawia się ekran końcowy ze statystykami i przyciskiem „Graj dalej”.
- **Naprawione wyglądy mieszkańców:** Kowal i Latarnik znów wyglądają jak powinni.
- Czas gry jest zliczany. Doszło 7 nowych osiągnięć.

### 0.17
- **Nowa wyspa 8: Wyspa Wiatrów.** Wietrzna łąka z klifami, sosnami wygiętymi przez wiatr i krążącymi mewami.
  - Do zbudowania są kolejno: krosno, pracownia żaglomistrza, wiatrak, stocznia i na końcu **większa łódź**.
  - W krośnie tka się płótno: 1 len = 1 płótno.
  - Śmigła wiatraka obracają się po zbudowaniu.
  - Większą łódź buduje się na pochylni stoczni. Po zwodowaniu stoi przy pomoście na każdej wyspie i płynie 2× szybciej.
  - Pojawia się też Żaglomistrz.
  - Nowe surowce: łupek, pióra (z gniazd mew przy klifach) i płótno. Doszły 4 nowe osiągnięcia.
- **Nowy górny pasek.** Pokazuje tylko surowce bieżącej wyspy, jako jeden rząd kafelków z ikonką i liczbą. Pełny kafelek ma czerwoną ramkę, a dotknięcie pokazuje nazwę. Cały plecak jest pod nowym przyciskiem „Plecak” na dole.
- **Kompaktowa karta celu**: tytuł i surowce w dwóch linijkach. Podpowiedź pokazuje się jako dymek na dole, gdy się zmienia.
- **Niebieska poświata planowanych budowli**: pulsujący zarys i płyta pod placem budowy, dobrze widoczne także na śniegu.
- **Granit jest twardy**: trzeba w niego uderzyć 2 razy na każdą sztukę.
- **Lód tnie się nożem**, z nową animacją cięcia, którą mają też inne surowce zbierane nożem.

### 0.16
- **Nowa wyspa 7: Mroźny Szczyt.** Zaśnieżona wyspa z górami, padającym śniegiem i ośnieżonymi świerkami. Przez środek ciągnie się zamarznięta rzeka: lód jest za cienki, żeby po nim przejść.
  - Do zbudowania są kolejno: schronisko, huta szkła, kolejka linowa i latarnia morska.
  - W hucie wytapia się szkło: 1 piasek + 1 węgiel = 1 szkło.
  - Kolejka linowa przewozi gondolą nad lodem: wystarczy wejść na stację.
  - Latarnia ma obracający się snop światła.
  - Po zapaleniu latarni pojawia się Latarnik. Od tej chwili plecak mieści o 8 więcej każdego surowca.
  - Nowe surowce: granit, lód i szkło. Doszły 4 nowe osiągnięcia.
- **„Tu jesteś” w wyborze wysp.** Wyspa, na której stoisz, jest na liście zielona z dopiskiem.
- **Napisy dłużej na ekranie.** Duży napis po ukończeniu budowli zostaje co najmniej 5 s (dłużej przy długim tekście), a podpowiedzi 4 s.
- **Podpisy nad budynkami.** Nad każdą ukończoną budowlą wisi lekki napis z jej nazwą. Nad budynkami, które coś robią, jest też przepis, np. piec „1 ruda + 1 węgiel = 1 sztabka”, cegielnia „1 glina + 1 piasek = 1 cegła” i warsztat „1 drewno = 1 deska”. Napisy są zawsze na wierzchu, nawet za drzewami.
- **Naprawiony most na Mokradłach.** Po ukończeniu w trakcie gry kamienny most nie stawał się lądem: postać płynęła po nim zamiast iść, a robot nie umiał przez niego przejść. Działało to dopiero po ponownym uruchomieniu gry.

### 0.15
- **Nowa wyspa 6: Koralowa Laguna.** To atol: pierścień lądu z palmami wokół płytkiej, turkusowej laguny pełnej koralowców.
  - Do zbudowania są kolejno: chatka rybacka, wędzarnia, latarenka na północnym brzegu i przystań na palach w lagunie.
  - W chatce wisi stara maska do nurkowania. Od tej chwili na dnie laguny widać ostrygi z perłami.
  - Koralowce zbiera się kilofem, pływając po lagunie, a muszle zbiera się na plaży.
  - Latarenka świeci po zbudowaniu, a po pomoście przystani można chodzić.
  - Po ukończeniu przystani pojawia się Rybaczka. Od tej chwili w wodzie poruszasz się tak szybko jak na lądzie.
  - Nowe surowce: koral, muszle i perły. Doszły 4 nowe osiągnięcia.
- **Kompaktowy pasek surowców.** Przy więcej niż 6 surowcach pasek ma 4 kolumny i pokazuje samą liczbę. Zapełnienie widać na pasku pod nazwą, a pełny surowiec robi się czerwony.
- **Po kładce na Mokradłach można chodzić** (wcześniej trzeba było przepłynąć).
- Plan gry: 10 wysp zamiast 12.

### 0.14
- **Nowa wyspa 5: Rzeczne Mokradła.** Największa z dotychczasowych wysp: przez środek płynie szeroka rzeka, wokół są stawy z liliami i pałkami wodnymi, rosną wierzby.
  - Do zbudowania są kolejno: kładka na palach, cegielnia, kamienny most i młyn wodny.
  - Kładka odsłania trzcinę.
  - W cegielni wypala się cegły: 1 glina + 1 piasek = 1 cegła.
  - Most otwiera północny brzeg.
  - Koło młyna obraca się w stawie przy rzece.
  - Po ukończeniu młyna pojawia się Młynarz. Od tej chwili pomocnik nosi 6 surowców naraz zamiast 3.
  - Nowe surowce: trzcina, piasek i cegły. Doszły 4 nowe osiągnięcia.
- **Robot wyznacza drogę.** Zamiast iść na wprost, szuka trasy po siatce wyspy (A*), omijając wodę, góry, budowle i drzewa.
  - Sam znajduje mostek na wyspie 3 i przechodzi nim w obie strony. Wcześniej stawał przy końcu mostka w drodze powrotnej.
  - Nie klinuje się już przy płotach ani między ciasno rosnącymi drzewami.
  - Kurs na drugi brzeg strumienia trwa około 27 s zamiast ponad minuty.
- **Naprawione: brak postępu przy kuźni.** Po odbudowie łodzi na wyspie 4 gra nie przełączała placu budowy na kuźnię, więc surowce nie trafiały na palenisko. Zapisy z tym błędem naprawiają się same po wczytaniu gry.
- **Jasne podpowiedzi przy piecu.** Karta celu mówi, czego brakuje do sztabek (1 ruda + 1 węgiel = 1 sztabka). Przy piecu z samą rudą albo samym węglem pojawia się komunikat, czego brakuje.
- **Długie napisy po ukończeniu budowli mieszczą się na ekranie.** Tytuł sam zmniejsza czcionkę, np. „Kamienny dom ukończony!”.

### 0.13
- **Nowa wyspa 4: Skaliste Wzgórza.** Na północy wznoszą się góry ze śnieżnymi szczytami.
  - Przy pierwszym przypłynięciu łódź rozbija się o skały przy pomoście i trzeba ją odbudować. Do okuć potrzebne są sztabki żelaza.
  - Do zbudowania są kolejno: kopalnia, piec hutniczy, łódź, kuźnia i kamienny dom.
  - Dopiero kopalnia odsłania złoża rudy żelaza.
  - W piecu wytapia się sztabki z rudy i węgla, podobnie jak deski w warsztacie.
  - Po zbudowaniu kuźni pojawia się Kowal. Od tej chwili zbierasz o 20% szybciej na wszystkich wyspach.
  - Nowe surowce: ruda, węgiel i sztabki. Doszły 4 nowe osiągnięcia.
- **Robot obchodzi budowle.** Kiedy natrafi na przeszkodę, idzie bokiem, a jeśli dalej stoi, próbuje z drugiej strony.
- **Wielkie drzewa i wielkie kamienie** odradzają się po 80 s (wcześniej po 60 s).
- **Zioła i żywica wyglądają inaczej.** Zioła to fioletowe kłosy na łodyżkach, a żywica to złamany pień oblany bursztynem, z wiaderkiem. Nie da się ich już pomylić z krzakami i drzewami.

### 0.12
- **Nowa wyspa 3: Grzybowy Las.** Jest większa od poprzednich, mglista, z olbrzymimi grzybami.
  - Przez środek płynie strumień, który dzieli las na dwie części.
  - Do zbudowania są 4 budowle: suszarnia, mostek, ogród ziołowy i chata zielarki.
  - Dopiero mostek otwiera drogę na północny brzeg.
  - Nowe surowce: grzyby, zioła i żywica ze starych sosen.
  - Po ukończeniu chaty pojawia się Zielarka. Od tej chwili surowce na wyspie odrastają 2× szybciej.
  - Doszły 4 nowe osiągnięcia.
- **Naprawiony zapis przy zmianie wysp.** Wcześniej po powrocie na poprzednią wyspę budowle trzeba było stawiać od nowa. Teraz postęp każdej wyspy jest zapisywany osobno. Zapisy zepsute przez ten błąd same się naprawiają: ukończone wcześniej budowle wracają.
- **Robot zbiera różne surowce.** Bierze ten surowiec, którego w skrzynce jest najmniej, i najpierw to, czego potrzebuje bieżąca budowla. Każdy surowiec ma w skrzynce swój limit, więc skrzynka nie zapcha się samym drewnem.
- **Nowy podtytuł na ekranie startowym:** „Zbieraj · Buduj · Odkrywaj wyspy”, na ciemnym tle dla lepszej czytelności.

### 0.11
- **Animacja wczytywania:** zaraz po uruchomieniu pokazuje się logo „Island Hut Hop!” z podskakującymi klockami i podpisem „by Trippeee”. Ekran ładowania systemu też ma to logo zamiast domyślnego. Dotknięcie pomija animację.
- **Pomocnik AI jest 2× wolniejszy:**
  - uderza co 6,4 → 2,8 s zależnie od poziomu,
  - chodzi wolniej,
  - odpoczywa chwilę przy skrzynce.

### 0.10
- **Ulepszenia postaci przebudowane:** każde ma 10 poziomów z mniejszymi krokami.
  - Plecak 12 → 30 miejsc, narzędzia 0,90 → 0,57 s, buty 3,5 → 5,0, płetwy 3 → 7 m, Pomocnik AI 3,2 → 1,4 s.
  - Poziomy blokują wyspy: na Plaży Rozbitka 1–3, od Zielonej Doliny 4–6, od wyspy 3 do 8, od wyspy 4 do 10 (Pomocnik: 1–4 w Dolinie, 5–7 od wyspy 3, 8–10 od wyspy 4).
  - Od poziomu 4 koszty wymagają surowców z Doliny (deski, glina, len).
  - Stare poziomy z zapisu przeliczają się na nową skalę, ale nie wyżej niż pozwala odwiedzona wyspa. Surowce w plecaku zostają.
- **Większe wyspy przy tej samej liczbie surowców:** Plaża Rozbitka ma promień 15, Zielona Dolina 18.
- **Warsztat i Stolarz** stoją na otwartej łące przed domem. Wokół nich i między nimi a kamerą nie rosną drzewa ani skały, które by je zasłaniały.
- **Czytelniejszy górny pasek:** kolorowy kwadracik przed każdym surowcem, mniejsza czcionka i więcej odstępu, więc 6 surowców mieści się bez ścisku.
- **Napisy w świecie** („Stolarz”, „Pomocnik”, „Skrzynka”, „+1 Deski”) mają większy rozmiar i grubszy ciemny kontur, więc są czytelne także na jasnej trawie.
- **Bez powtórek komunikatów:** karta u góry mówi, co jest celem albo co ukończono i jaka jest nagroda, a dolny komunikat podpowiada następny krok.
- Aktualizacja w grze pokazuje rozmiar pliku do pobrania: na przycisku („Aktualizuj do … (45,2 MB)”), w oknie aktualizacji i w trakcie pobierania („18,1 MB / 45,2 MB”).

### 0.09
- **Wyspa 2: Zielona Dolina.** Po naprawie łodzi dotknij „Wypłyń!” i wybierz wyspę.
  - Nowe surowce: glina (łopata), len (nóż), drzewa brzozy i świerki.
  - Najpierw budujesz **warsztat stolarski** (Drewno 10, Kamień 6). Przy gotowym warsztacie postać sama robi **deski** z drewna (1 drewno → 1 deska).
  - Potem **drewniany dom** w 4 etapach:
    - Fundament: Kamień 10, Glina 8,
    - Ściany: Deski 14, Drewno 6,
    - Drzwi i okna: Deski 6, Len 8, Glina 4,
    - Dach: Deski 10, Glina 8, Len 4.
  - Po ukończeniu domu wprowadza się **Stolarz**. Od tej chwili warsztat robi deski 2× szybciej.
- **Rejsy:** okno „Dokąd płyniemy?” z listą wysp. Na Plażę Rozbitka można wracać, a Wyspa 3 jest oznaczona „wkrótce”. Każda wyspa pamięta swój postęp.
- **Górny pasek:** pokazuje surowce potrzebne na danej wyspie (na wyspie 2 w dwóch rzędach).
- **Strzałka i GPS:** prowadzą do aktualnego celu, a gdy brakuje desek, do warsztatu.
- **Poprawka:** żółty zarys postaci włącza się tylko wtedy, gdy postać faktycznie stoi za budowlą, koroną drzewa, skałą albo warsztatem. Na otwartej przestrzeni postać ma zawsze normalne kolory, niezależnie od telefonu.
- **Dźwięki:** piła i kopanie.
- **Większe wyspy:** Plaża Rozbitka ma promień 13 zamiast 11, a Zielona Dolina 15. Każda kolejna wyspa będzie większa i inna.
- **Zielona Dolina ma własny krajobraz:** falisty brzeg z zatoczkami, staw z liliami, kamienną ścieżkę od domu do pomostu i łąkę pełną kwiatów.
- **Wielki dąb i wielki głaz** (po 2 na wyspie): uderza się w nie wolniej, ale każde uderzenie daje 4 drewna albo 4 kamienie. Odrastają po 60 s.
- **Pomocnik AI** (ulepszenie dostępne od wyspy 2):
  - kosztuje Deski 12, Kamień 12, Glina 10, Len 8,
  - to mały robot, który sam zbiera surowce potrzebne do aktualnego celu i znosi je do skrzynki,
  - gdy staniesz przy skrzynce, surowce przejdą do plecaka,
  - 3 poziomy (uderzenie co 3,0 → 2,2 → 1,5 s), skrzynka mieści 30 sztuk.
- **30 osiągnięć:**
  - okienko pojawia się po zdobyciu każdego z nich,
  - lista z postępem jest w Menu → Osiągnięcia,
  - na początku gry jest ich niewiele (szałas, wielki dąb lub głaz, pływanie, łódź), a większość wpada później,
  - postęp ze starych zapisów zalicza się automatycznie.

### 0.08
- Poprawka: postać nie ma już żółtych prześwitów na sobie. Żółty zarys pojawia się tylko wtedy, gdy postać jest naprawdę zasłonięta przez budynek albo drzewo.

### 0.07
- Łódź trzeba naprawić. To druga budowa na wyspie, w dwóch etapach:
  - Kadłub: Drewno 12, Kamień 4,
  - Maszt i żagiel: Drewno 6, Liście 10.
  - Surowce zanosi się na koniec pomostu, a łódź zmienia wygląd po każdym etapie. Karta celu, strzałka i GPS prowadzą do łodzi.
- Efekt ukończenia budowli: gdy wyląduje ostatni klocek, szałas podskakuje, gra krótki dżingiel, lecą konfetti i pojawia się duży napis „Szałas ukończony!”. To samo dzieje się po naprawie łodzi.
- Zoom: przybliżanie i oddalanie widoku dwoma palcami (na komputerze kółkiem myszy). Ustawienie zapamiętuje się.

### 0.06
- Ekran startowy z tytułem Island Hut Hop. W tle kamera krąży wokół wyspy. Przyciski:
  - „Graj” przy pierwszym uruchomieniu,
  - „Kontynuuj” i „Nowa gra” (z potwierdzeniem), gdy jest zapis,
  - „Ustawienia”.
- „GPS”: przesuwające się strzałki na ziemi i wodzie prowadzą od postaci do celu. Po ukończeniu szałasu wskazują łódź, a wcześniej, gdy niesiesz surowce, plac budowy.
- Postać porusza się na starcie o 30% wolniej (prędkość 3,5 zamiast 5,0). Buty przyspieszają ją do 5,8.
- Osobne narzędzia: siekiera do drewna, kilof do kamienia, nóż do liści i wodorostów. Ich kolor zależy od poziomu narzędzi.
- Animacja zamachu jest zgrana z szybkością zbierania: narzędzie trafia w cel dokładnie w chwili uderzenia, a po ulepszeniu przyspiesza razem z nim.
- Wodorosty w morzu wokół wyspy dają liście. Część rośnie dalej i trzeba ulepszyć płetwy, żeby do nich dopłynąć.
- Budowa:
  - każdy klocek pojawia się osobno, w równym rytmie, z własnym, zawsze tym samym dźwiękiem drewnianego „toku”,
  - rosnąca melodia przy oddawaniu została usunięta,
  - oddawanie jest wolniejsze (co 0,45 s), a lot surowca na budowę dłuższy.
- W panelu ulepszeń jednostka nie spada już sama do nowej linii (np. „12 → 16 szt.”).

### 0.05
- Zbieranie surowców jest 2 razy wolniejsze na każdym poziomie narzędzi (na start uderzenie co 0,9 s).
- Oddawanie materiałów daje więcej satysfakcji:
  - każdy kolejny oddany surowiec gra nutę wyżej i powstaje z tego melodia,
  - komplet jednego surowca na etap kończy dzwonek i napis „… gotowe!”,
  - nowy, cieplejszy dźwięk oddania i miękki „pop” stawianych klocków.
- Okna (menu, ustawienia, ulepszenia, aktualizacja) przyciemniają resztę ekranu i blokują przyciski w tle. Dotknięcie poza oknem ulepszeń lub aktualizacji je zamyka.
- To pierwsza wersja, na którą można zaktualizować grę z poziomu 0.04 przyciskiem w grze.

### 0.04
- Wbudowana aktualizacja bez dodatkowych aplikacji. Gdy jest nowa wersja, dotknij „Aktualizuj do …”. Gra pobierze plik z paskiem postępu i otworzy instalator Androida, a Ty potwierdzasz jednym dotknięciem.
  - Przy pierwszej aktualizacji Android poprosi o zgodę na instalowanie aplikacji z tej gry.
  - Jeśli coś pójdzie nie tak, jest przycisk „Pobierz przez przeglądarkę”.

### 0.03
- Nowa nazwa gry: **Island Hut Hop**. Pierwszy gotowy plik APK z automatycznymi aktualizacjami przez Obtainium.
- Plecak ma osobny limit na każdy surowiec (12 → 35), więc drewno nie zablokuje miejsca na kamień.
- Oddawanie materiałów jest 2 razy wolniejsze niż w 0.02 (co 0,32 s), a lot surowca na budowę trwa dłużej.
- Czytelniejszy interfejs:
  - paski zapełnienia plecaka zmieniają kolor (zielony, żółty, czerwony),
  - cel z paskami postępu jest w jednej karcie pod górnym paskiem, a napis nad budową zniknął,
  - komunikaty mają ciemne tło,
  - tekst nad surowcami ma mocniejszy obrys.
- Menu w prawym górnym rogu:
  - zapis gry,
  - ustawienia (głośność dźwięków, głośność muzyki, 30 lub 60 FPS),
  - nowa gra z potwierdzeniem,
  - wyjście z gry.
- Woda z falami, zmarszczkami, pianą przy brzegu i ciemniejszym kolorem dalej od wyspy.
- Detale na wyspie: kępki trawy, kwiaty, grzyby, muszle, rozgwiazdy, kamyki i wyrzucone drewno.
- Efekty:
  - drzewa i skały trzęsą się przy uderzeniu,
  - kosteczki surowca lecą do plecaka, a plecak podskakuje,
  - przy stawianiu klocków unosi się pył,
  - kamera drga po ukończeniu etapu,
  - po ukończeniu szałasu lecą konfetti.
- Dźwięki: siekiera, kilof, liście, zbieranie, oddawanie, stawianie klocków, ukończenie etapu i budowli, ulepszenie, plusk i pływanie. Do tego spokojna muzyka w tle.
- Pomost i łódź: po ukończeniu szałasu łódź zostaje naprawiona, a przycisk „Wypłyń!” uruchamia animację rejsu i zapowiedź wyspy 2.
- Żółta strzałka pokazuje, dokąd iść.
- Gra sprawdza przy starcie, czy na GitHubie jest nowsza wersja.

### 0.02
- Pasek ilości i odrastania nad surowcami, pieńki po ścięciu.
- Półprzezroczyste liście i żółta sylwetka postaci za przeszkodami.
- Pływanie wokół wyspy.
- Ulepszenia postaci: plecak, narzędzia, buty i płetwy.
- Wolniejsze oddawanie materiałów, palmy i dęby, numer wersji na ekranie.

### 0.01
- Pierwsza wyspa, zbieranie drewna, kamienia i liści, szałas w 3 etapach, autozapis.
