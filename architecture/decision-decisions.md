# Workspace Setup Planning – döntési napló

Projekt: [ptrvcs/workspace](https://github.com/ptrvcs/workspace)

| ID | Dátum | Korlát | Állapot | Következő ellenőrzés |
| --- | --- | --- | --- | --- |
| [WS-001](#ws-001) | 2026-12-29 | A Dell nélkül nem tudom ellenőrizni a Codex Remote beállítását | Nyitott | Amikor újra nálam van a Dell |
| [WS-002](#ws-002) | 2026-12-29 | A helyi munkamenet nélkül elveszhet a folytatáshoz szükséges kontextus | Javaslat | A következő munkamenet lezárásakor |
| [WS-003](#ws-003) | 2026-12-29 | GitHub-hozzáférés a Dell nélkül | PR megnyitva | Meglévő PR frissítése és visszaolvasása |

Nyitott ügyben az első megfigyelést őrizd meg. A próba után írd be a dátumot, az eredményt és a fennmaradó korlátot. Csak sikeres ellenőrzés után jelöld igazoltnak a megoldást.

## WS-001

### A VS Code-ban indított munkamenet távoli elérése

**Megfigyelés.** A Dell Precision 7550-en indított Codex-beszélgetés megjelent az asztali alkalmazásban. Androidon nem találtam. A Dell jelenleg nincs nálam, így a távoli hozzáférést nem tudom helyben ellenőrizni vagy beállítani. A hiba oka ismeretlen.

**Döntés.** A végrehajtás az Ubuntu gépen marad. A cél ugyanannak a munkamenetnek a követése telefonról és irányítása a Huawei MatePadről. A Codex Remote az első kipróbálandó megoldás.

**Megelőzés indulás előtt**, ha távoli munkát tervezek

- [ ] Ellenőrzöm a Dell tápellátását, hálózatát és azt, hogy a tervezett használat alatt ébren marad-e.
- [ ] A telefonon mobilhálózatra váltok, és megnyitom a konkrét VS Code-munkamenetet.
- [ ] A tabletről ugyanabban a szálban kérek egy rövid állapotjelentést fájlmódosítás nélkül.
- [ ] Ellenőrzöm a Dell képernyőjén, hogy az üzenet és a válasz az eredeti szálba került.
- [ ] Elmentem a folytatáshoz szükséges állapotot a [WS-002](#ws-002) szerint.

**Első próba a Dellnél.** Rögzítem a Codex verzióját, a futtatás helyét (Ubuntu vagy Dev Container), valamint azt, hogy azonos fiókot és munkaterületet használok-e. Ellenőrzöm az elérhető párosítási lehetőségeket. Párosítási kódot vagy más titkot nem mentek a naplóba.

**Elfogadási feltétel.** Telefonon látszik az eredeti előzmény, a tabletről érkező kérésre ugyanaz a szál válaszol, és a végrehajtás a Dellen marad. Ha csak új szál indítható, az eredmény részleges.

**Próbanapló**

| Dátum | Környezet | Gép látható | Eredeti szál látható | Válasz ugyanott | Következő lépés |
| --- | --- | --- | --- | --- | --- |
| 2026-12-29 | Dell / Android | Ismeretlen | Nem találtam | Nem tesztelt | Helyi ellenőrzés és próba mobilhálózatról |

## WS-002

### Folytatás, ha a Dell nem érhető el

**Kockázat.** A távoli Git-repóból önmagában nem derül ki, mi maradt csak helyben, melyik teszt futott le, vagy milyen döntésre vár az agent.

**Javaslat.** Eszközváltás előtt a projekt Gitben verziózott jegyzetében rögzítem az alábbi rövid átadást. Ellenőrzöm, hogy a távoli ágon is olvasható. Gondoskodom róla, hogy a jegyzet csak a projektben megosztható információt tartalmazza.

- Dátum, projekt, ág és az utolsó feltöltött kódcommit azonosítója
- Elkészült munka és utolsó ellenőrzött teszteredmény
- Csak helyben lévő változások és ismeretlen állapotú futások
- Nyitott döntés vagy akadály
- Következő konkrét lépés és a hozzá szükséges gép

**Tartalék munkamenet.** A telefonról elérhető jegyzet alapján folytatható a tervezés és a kód átnézése. A helyi futás állapotát ellenőrzésig ismeretlennek jelölöm. Ugyanazt a módosítást nem indítom el párhuzamosan.

**Elfogadási feltétel.** A következő átadás után kizárólag telefonról, a Dell elérése nélkül meg tudom nevezni az utolsó ellenőrzött állapotot, a hiányzó helyi változásokat és a következő lépést.

## WS-003

### GitHub-hozzáférés a fejlesztői géptől függetlenül

**Megfigyelés.** A publikus repót a GitHub API-n keresztül olvasni tudtam. Ugyanakkor a távoli munkakörnyezetben a Git TLS-tanúsítványellenőrzése hibát jelzett, a GitHub CLI pedig nem volt bejelentkezve. A tanúsítványhiba pontos oka ismeretlen.

**Döntés.** A dokumentációt a Dell nélkül is lehessen módosítani a hitelesített GitHub-integrációval, külön ágon, pull requesten keresztül. A [Dev Container Git-hitelesítését](design.md) és a Codex Remote elérését ettől függetlenül ellenőrzöm.

**Megelőzés eszközváltás előtt**

- [ ] Ellenőrzöm, hogy a megfelelő GitHub-fiókkal látom a repót és a PR forráságát.
- [ ] Az első tervezett módosítás után visszaolvasom a commitot és a PR fájllistáját. A publikus fájlok olvasása önmagában nem igazolja az írási jogot.

**Tartalék megoldás.** Ha az írás sikertelen, elmentem a Markdown-változatot a célág és a kiinduló commit azonosítójával. A hozzáférés helyreállása után összevetem az ág aktuális tartalmával.

**Elfogadási feltétel.** A Dell használata nélkül a meglévő [#1 PR](https://github.com/ptrvcs/workspace/pull/1) fájllistáján megjelenik ez a napló, és a forráságról visszaolvasott tartalom egyezik az elküldött változattal.

## Új bejegyzés sablonja

Az új azonosítót vedd fel a felső táblázatba is.

- **Azonosító, dátum, állapot**
- **Megfigyelés és hatás** – mi történt, miben akadályozott?
- **Ok** – mi igazolt, mi feltételezés?
- **Döntés és indoklás** – milyen megoldást választottam, milyen kompromisszummal?
- **Megelőzés** – mikor, ki, mit ellenőriz?
- **Tartalék megoldás** – hogyan folytatható a munka a korlát fennállásakor?
- **Elfogadási feltétel** – milyen próbával igazolható a megoldás?
- **Utánkövetés** – próba dátuma, eredmény, fennmaradó kockázat, következő felülvizsgálat
