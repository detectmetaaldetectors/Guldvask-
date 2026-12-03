// Alle teksten van het spel in drie talen: Nederlands, Svenska en English.

const LANG_KEY = 'lilla-guldbacken-lang';

export const LANGS = [
  { code: 'nl', label: 'Nederlands', flag: '🇳🇱', locale: 'nl-NL' },
  { code: 'sv', label: 'Svenska', flag: '🇸🇪', locale: 'sv-SE' },
  { code: 'en', label: 'English', flag: '🇬🇧', locale: 'en-GB' },
];

const S = {
  nl: {
    'meta.title': 'Lilla Guldbäcken – goudzoeken in Zweden',
    'meta.desc': 'Een rustig goudzoekspel in Zweden. Was het grind van de beek, vind goud en maak van een leeg rood huisje een thuis.',
    'title.sub': 'Een rustig goudzoekspel in Zweden',
    'title.play': 'Spelen',
    'title.continue': 'Verder spelen',
    'title.tagline': 'Geen haast, geen tijdslimiet. Alleen de beek, het goud en je kleine rode huisje.',
    'title.foot': 'Je voortgang blijft op dit apparaat bewaard',
    'title.lang': 'Taal',

    'letter.from': 'Een brief van tante Britt',
    'letter.p1': 'Lieve jij,',
    'letter.p2': 'Het kleine rode huisje bij de beek in Småland is nu van jou. Het is nog leeg, maar het heeft een goed hart.',
    'letter.p3': 'In de beek glinstert soms iets. Pak mijn oude pan en was het grind: schud goed, dan zakt het goud naar de bodem en spoelt het lichte zand weg. De goudsmid in het dorp koopt alles wat je vindt.',
    'letter.p4': 'En zorg goed voor Kanelbulle, de kat. Hij woont er al langer dan jij.',
    'letter.sign': 'Kram, Britt',
    'letter.go': 'Naar de beek',

    'tab.beek': 'Beek', 'tab.dorp': 'Dorp', 'tab.stuga': 'Stuga', 'tab.rugzak': 'Rugzak',
    'top.dorp': 'Dorp', 'top.dorpSub': 'Byn · Småland',
    'top.stuga': 'Jouw stuga', 'top.stugaSub': 'Småland',
    'top.rugzak': 'Rugzak', 'top.rugzakSub': 'Ryggsäck',
    'clock.day': 'Dag {n}',

    'step.sieve': 'Zeven', 'step.soak': 'Klei', 'step.shake': 'Schudden', 'step.tilt': 'Spoelen', 'step.reveal': 'Goud',
    'ctl.scoop': '🪣 Schep grind in de zeef',
    'ctl.sleepNow': '🌙 Naar huis om te slapen',
    'ctl.motionOn': '📱 Bewegen: aan', 'ctl.motionOff': '📱 Bewegen: uit',
    'ctl.sieve': '↔ Houd vast: schud de zeef',
    'ctl.stones': '🪨 Gooi de stenen weg',
    'ctl.knead': '✊ Houd vast: kneed de klei',
    'ctl.mSettled': 'Goud gezakt', 'ctl.mSand': 'Licht zand over',
    'ctl.shake': '↔ Schud', 'ctl.tilt': '⤴ Kantel',
    'ctl.lift': '👐 Til de pan op',
    'ctl.takeAll': '🧪 Zuig het zichtbare goud op',
    'pan.aria': 'Je goudpan. Veeg heen en weer om te schudden, veeg omhoog om te kantelen en te spoelen, tik op stenen en klei.',
    'pan.empty': 'Lege pan',
    'pan.notStone': 'Geen steen! ',
    'pan.lost': '{name} weggespoeld…',


    'toast.loss': '💧 Oei, er spoelde iets mee over de rand.',
    'toast.covered': 'Er ligt nog zand op.',
    'toast.newFind': '✨ Nieuw in je verzameling: <b>{name}</b>',
    'toast.evening': '🌅 De zon zakt achter de bomen. Ga nog even door of slaap in je stuga.',
    'toast.late': '🌙 Het is al laat. Kanelbulle wacht thuis op je.',
    'toast.welcome': '🚂 Welkom bij <b>{name}</b> ({region}).',
    'toast.motionDenied': 'Je telefoon gaf geen toestemming voor bewegen.',
    'toast.motionOn': '📱 Bewegen staat aan.',
    'toast.boughtPan': 'Je hebt nu een <b>{name}</b>!',
    'toast.usePan': 'Je gebruikt nu: {name}.',
    'toast.boughtTool': 'Gekocht: <b>{name}</b>.',
    'toast.furn': '🏡 <b>{name}</b> staat nu in je stuga.',
    'toast.sold': '🪙 Verkocht voor <b>{amount}</b>',
    'toast.allDone': '🎉 Je stuga is helemaal af. Wat een thuis!',

    'cat.1': 'Mjau! 🐾', 'cat.2': 'Kanelbulle spint tevreden.', 'cat.3': 'Kanelbulle kijkt naar een vlinder.', 'cat.4': 'Kanelbulle wil een stukje vis.', 'cat.5': 'Kanelbulle geeft kopjes.',

    'shop.guldsmed': 'Goudsmid', 'shop.jarn': 'IJzerwaren', 'shop.snickare': 'Meubels', 'shop.station': 'Station',
    'shop.astrid': 'Goudsmid Astrid',
    'shop.astridHas': 'Wat heb je vandaag gevonden? Laat eens zien…',
    'shop.astridEmpty': 'Je buidel is leeg. Ga naar de beek en kom terug met iets moois!',
    'shop.rate': 'Goudprijs vandaag',
    'shop.rateUp': 'Goed moment om goud te verkopen!',
    'shop.rateDown': 'Lage prijs. Misschien morgen beter?',
    'shop.rateEven': 'Een gewone dag.',
    'shop.sell': 'Verkoop',
    'shop.sellAll': 'Verkoop alles voor {amount}',
    'shop.sven': 'Sven van de ijzerwinkel',
    'shop.svenSays': 'Een goede pan is het halve werk.',
    'shop.pans': 'Pannen', 'shop.tools': 'Gereedschap',
    'shop.inUse': 'In gebruik', 'shop.use': 'Gebruik', 'shop.have': 'Heb je',
    'shop.bonus1': '+1 vondst per pan', 'shop.bonusN': '+{n} vondsten per pan',
    'shop.lars': 'Meubelmaker Lars',
    'shop.larsSays': 'Alles met de hand gemaakt, van Zweeds grenenhout.',
    'shop.inStuga': 'In je stuga',
    'shop.stationName': 'Het station',
    'shop.stationSays': 'Met de trein kom je bij nieuwe beken, steeds verder naar het noorden.',
    'shop.here': 'Je bent hier', 'shop.go': 'Reis hierheen', 'shop.ticket': 'Kaartje {amount}',

    'stuga.aria': 'Jouw kamer in de stuga',
    'stuga.m0': 'Een leeg kamertje met een koude vloer.',
    'stuga.m1': 'Het begint al ergens op te lijken.',
    'stuga.m2': 'Het wordt echt gezellig hier. <i>Mysigt!</i>',
    'stuga.m3': 'Bijna af. Wat ontbreekt er nog?',
    'stuga.m4': '🎉 Je stuga is helemaal af. Dit is je thuis.',
    'stuga.mys': 'Gezelligheid <i>(mys)</i>',
    'stuga.sleep': '🌙 Slapen tot morgen',
    'stuga.shop': '🪑 Naar de meubelmaker',
    'sleep.day': 'Dag {n}',
    'sleep.ok': 'Goedemorgen!',

    'bag.pouch': 'In je buidel',
    'bag.value': 'Waarde bij de goudsmid vandaag: <b>{amount}</b>',
    'bag.empty': 'Nog niets.',
    'bag.collection': 'Verzameling',
    'bag.unknown': 'Nog niet gevonden',
    'bag.days': 'Jouw dagen',
    'bag.sDays': 'Dagen in Zweden', 'bag.sPans': 'Pannen gewassen', 'bag.sGold': 'Stukjes goud gevonden', 'bag.sEarned': 'Verdiend bij de goudsmid',
    'bag.settings': 'Instellingen',
    'bag.language': 'Taal',
    'bag.soundOn': '🔊 Geluid staat aan', 'bag.soundOff': '🔇 Geluid staat uit',
    'bag.vibOn': '📳 Trillen staat aan', 'bag.vibOff': '📴 Trillen staat uit',
    'bag.install': '📱 Op je beginscherm zetten',
    'bag.reset': 'Opnieuw beginnen',
    'reset.title': 'Opnieuw beginnen?',
    'reset.text': 'Je geld, vondsten en meubels zijn dan weg.',
    'reset.no': 'Nee, toch niet', 'reset.yes': 'Ja, opnieuw',
    'install.title': 'Op je beginscherm',
    'install.ios': '<b>iPhone:</b> tik in Safari op de deel-knop <span class="kbd">⬆︎</span> en kies <b>Zet op beginscherm</b>.',
    'install.android': '<b>Android:</b> tik in Chrome op <span class="kbd">⋮</span> en kies <b>Toevoegen aan startscherm</b>.',
    'install.after': 'Daarna start het spel als een gewone app, zonder adresbalk, en werkt het ook zonder internet.',
    'ok': 'Oké',
    'rotate': 'Draai je telefoon rechtop om verder te spelen',
    'update': 'Er is een nieuwe versie. <b>Tik hier</b> om te verversen.',

    'find.flake': 'Goudschilfertje', 'find.grain': 'Goudkorrel', 'find.nugget': 'Goudklompje', 'find.garnet': 'Granaat',
    'find.quartz': 'Bergkristal', 'find.amethyst': 'Amethist', 'find.copper': 'Kopererts', 'find.magnetite': 'IJzererts',
    'find.fossil': 'Orthoceras-fossiel', 'find.coin': 'Oude öre-munt', 'find.bead': 'Vikingkraal', 'find.meteorite': 'Stukje meteoriet',

    'loc.adelfors': 'Ädelfors-beek', 'loc.falun': 'Dalälven bij Falun', 'loc.lannavaara': 'Lannavaara-beek', 'loc.kiruna': 'Fjällbeek bij Kiruna',
    'blurb.adelfors': 'Een stille bosbeek tussen de dennen. Hier zochten mensen al 300 jaar geleden naar goud.',
    'blurb.falun': 'Brede rivier vlak bij de oude kopermijn. Hier komt de rode verf van alle Zweedse huisjes vandaan.',
    'blurb.lannavaara': 'Hoog in het noorden, tussen de berken. Het koude water verstopt hier mooie korrels.',
    'blurb.kiruna': 'Een bergbeek onder het noorderlicht. Het rijkste goud van het land, en soms iets uit de ruimte.',

    'pan.tin': 'Blikken pan', 'pan.copper': 'Koperen pan', 'pan.riffle': 'Ribbelpan', 'pan.master': 'Meesterpan',
    'pdesc.tin': 'Je oude, gedeukte pan. Hij doet het nog prima.',
    'pdesc.copper': 'Wast sneller en er blijft meer in liggen.',
    'pdesc.riffle': 'Ribbels houden het goud vast terwijl het zand wegspoelt.',
    'pdesc.master': 'Handgemaakt in Mora. De beste pan van Zweden.',
    'tool.sieve': 'Grote zeef', 'tdesc.sieve': 'Zeven gaat bijna twee keer zo snel.',
    'tool.loupe': 'Loep', 'tdesc.loupe': 'In de laatste stap zie je goud eerder glinsteren onder het zwarte zand.',

    'furn.rug': 'Gestreept lappenkleed', 'furn.plant': 'Geranium op de vensterbank', 'furn.curtains': 'Gordijnen met ruitjes',
    'furn.chairs': 'Twee houten stoelen', 'furn.table': 'Tafel van grenenhout', 'furn.catbed': 'Mand voor Kanelbulle',
    'furn.dalahorse': 'Rood Dalapaardje', 'furn.shelf': 'Wandplank met potjes', 'furn.lamp': 'Warme leeslamp',
    'furn.painting': 'Schilderij van een eland', 'furn.advent': 'Lichtgevende ster in het raam', 'furn.bed': 'Bed met lappendeken',
    'furn.books': 'Boekenkast', 'furn.wallpaper': 'Behang met bloemetjes', 'furn.stove': 'Witte tegelkachel', 'furn.clock': 'Staande Mora-klok',

    'note.0': 'De buurvrouw heeft kanelbullar op je stoep gezet. Ze ruiken naar kaneel en kardemom.',
    'note.1': 'Er hangt mist boven de beek. De dennen staan er stil bij.',
    'note.2': 'Kanelbulle heeft de hele nacht op je voeten geslapen.',
    'note.3': 'Een eland keek vanochtend nieuwsgierig door het raam.',
    'note.4': 'Het ruikt naar koffie en vers hout. Tijd voor een rustige dag.',
    'note.5': 'De lucht is helder en koud. Het water zal vandaag mooi glinsteren.',
    'note.6': 'Op de radio zingen ze een oud volksliedje. Je neuriet mee.',
    'note.7': 'Een roodborstje zit op de vensterbank en kijkt je aan.',
    'note.8': 'Je hebt goed geslapen. De beek ruist al buiten.',
    'note.9': 'Er ligt een briefje van de goudsmid: "Kom gerust langs, ik heb koffie."',
  },

  sv: {
    'meta.title': 'Lilla Guldbäcken – guldvaskning i Sverige',
    'meta.desc': 'Ett lugnt guldvaskningsspel i Sverige. Vaska gruset i bäcken, hitta guld och gör en tom röd stuga till ett hem.',
    'title.sub': 'Ett lugnt guldvaskningsspel i Sverige',
    'title.play': 'Spela',
    'title.continue': 'Fortsätt spela',
    'title.tagline': 'Ingen brådska, ingen tidsgräns. Bara bäcken, guldet och din lilla röda stuga.',
    'title.foot': 'Dina framsteg sparas på den här enheten',
    'title.lang': 'Språk',

    'letter.from': 'Ett brev från moster Britt',
    'letter.p1': 'Kära du,',
    'letter.p2': 'Den lilla röda stugan vid bäcken i Småland är din nu. Den är fortfarande tom, men den har ett gott hjärta.',
    'letter.p3': 'Ibland glittrar det i bäcken. Ta min gamla vaskpanna och vaska gruset: skaka ordentligt, så sjunker guldet till botten och den lätta sanden spolas bort. Guldsmeden i byn köper allt du hittar.',
    'letter.p4': 'Och ta väl hand om Kanelbulle, katten. Han har bott där längre än du.',
    'letter.sign': 'Kram, Britt',
    'letter.go': 'Till bäcken',

    'tab.beek': 'Bäcken', 'tab.dorp': 'Byn', 'tab.stuga': 'Stugan', 'tab.rugzak': 'Ryggsäck',
    'top.dorp': 'Byn', 'top.dorpSub': 'Småland',
    'top.stuga': 'Din stuga', 'top.stugaSub': 'Småland',
    'top.rugzak': 'Ryggsäck', 'top.rugzakSub': 'Fynd & samling',
    'clock.day': 'Dag {n}',

    'step.sieve': 'Sålla', 'step.soak': 'Lera', 'step.shake': 'Skaka', 'step.tilt': 'Skölj', 'step.reveal': 'Guld',
    'ctl.scoop': '🪣 Ös grus i sållet',
    'ctl.sleepNow': '🌙 Gå hem och sov',
    'ctl.motionOn': '📱 Rörelse: på', 'ctl.motionOff': '📱 Rörelse: av',
    'ctl.sieve': '↔ Håll in: skaka sållet',
    'ctl.stones': '🪨 Kasta bort stenarna',
    'ctl.knead': '✊ Håll in: knåda leran',
    'ctl.mSettled': 'Guldet har sjunkit', 'ctl.mSand': 'Lätt sand kvar',
    'ctl.shake': '↔ Skaka', 'ctl.tilt': '⤴ Luta',
    'ctl.lift': '👐 Lyft pannan',
    'ctl.takeAll': '🧪 Sug upp det synliga guldet',
    'pan.aria': 'Din vaskpanna. Svep fram och tillbaka för att skaka, svep uppåt för att luta och skölja, tryck på stenar och lera.',
    'pan.empty': 'Tom panna',
    'pan.notStone': 'Ingen sten! ',
    'pan.lost': '{name} spolades bort…',


    'toast.loss': '💧 Oj, något spolades över kanten.',
    'toast.covered': 'Det ligger fortfarande sand ovanpå.',
    'toast.newFind': '✨ Nytt i din samling: <b>{name}</b>',
    'toast.evening': '🌅 Solen går ner bakom träden. Fortsätt en stund till eller sov i din stuga.',
    'toast.late': '🌙 Det är sent nu. Kanelbulle väntar på dig hemma.',
    'toast.welcome': '🚂 Välkommen till <b>{name}</b> ({region}).',
    'toast.motionDenied': 'Telefonen gav inte tillåtelse för rörelse.',
    'toast.motionOn': '📱 Rörelse är på.',
    'toast.boughtPan': 'Nu har du en <b>{name}</b>!',
    'toast.usePan': 'Du använder nu: {name}.',
    'toast.boughtTool': 'Köpt: <b>{name}</b>.',
    'toast.furn': '🏡 <b>{name}</b> står nu i din stuga.',
    'toast.sold': '🪙 Sålt för <b>{amount}</b>',
    'toast.allDone': '🎉 Din stuga är helt klar. Vilket hem!',

    'cat.1': 'Mjau! 🐾', 'cat.2': 'Kanelbulle spinner nöjt.', 'cat.3': 'Kanelbulle tittar på en fjäril.', 'cat.4': 'Kanelbulle vill ha en bit fisk.', 'cat.5': 'Kanelbulle stångar dig kärleksfullt.',

    'shop.guldsmed': 'Guldsmed', 'shop.jarn': 'Järnhandel', 'shop.snickare': 'Snickare', 'shop.station': 'Station',
    'shop.astrid': 'Guldsmed Astrid',
    'shop.astridHas': 'Vad har du hittat i dag? Får jag se…',
    'shop.astridEmpty': 'Din pung är tom. Gå till bäcken och kom tillbaka med något fint!',
    'shop.rate': 'Guldpris i dag',
    'shop.rateUp': 'Bra läge att sälja guld!',
    'shop.rateDown': 'Lågt pris. Kanske bättre i morgon?',
    'shop.rateEven': 'En vanlig dag.',
    'shop.sell': 'Sälj',
    'shop.sellAll': 'Sälj allt för {amount}',
    'shop.sven': 'Sven i järnhandeln',
    'shop.svenSays': 'En bra panna är halva jobbet.',
    'shop.pans': 'Vaskpannor', 'shop.tools': 'Verktyg',
    'shop.inUse': 'Används', 'shop.use': 'Använd', 'shop.have': 'Har du',
    'shop.bonus1': '+1 fynd per panna', 'shop.bonusN': '+{n} fynd per panna',
    'shop.lars': 'Snickaren Lars',
    'shop.larsSays': 'Allt är handgjort av svensk furu.',
    'shop.inStuga': 'I din stuga',
    'shop.stationName': 'Stationen',
    'shop.stationSays': 'Med tåget kommer du till nya bäckar, allt längre norrut.',
    'shop.here': 'Du är här', 'shop.go': 'Res hit', 'shop.ticket': 'Biljett {amount}',

    'stuga.aria': 'Ditt rum i stugan',
    'stuga.m0': 'Ett tomt litet rum med ett kallt golv.',
    'stuga.m1': 'Det börjar likna något.',
    'stuga.m2': 'Nu blir det riktigt mysigt här.',
    'stuga.m3': 'Nästan klart. Vad saknas?',
    'stuga.m4': '🎉 Din stuga är helt klar. Det här är ditt hem.',
    'stuga.mys': 'Mysfaktor',
    'stuga.sleep': '🌙 Sov till i morgon',
    'stuga.shop': '🪑 Till snickaren',
    'sleep.day': 'Dag {n}',
    'sleep.ok': 'God morgon!',

    'bag.pouch': 'I din pung',
    'bag.value': 'Värde hos guldsmeden i dag: <b>{amount}</b>',
    'bag.empty': 'Inget än.',
    'bag.collection': 'Samling',
    'bag.unknown': 'Inte hittad än',
    'bag.days': 'Dina dagar',
    'bag.sDays': 'Dagar i Sverige', 'bag.sPans': 'Vaskade pannor', 'bag.sGold': 'Guldbitar hittade', 'bag.sEarned': 'Intjänat hos guldsmeden',
    'bag.settings': 'Inställningar',
    'bag.language': 'Språk',
    'bag.soundOn': '🔊 Ljud på', 'bag.soundOff': '🔇 Ljud av',
    'bag.vibOn': '📳 Vibration på', 'bag.vibOff': '📴 Vibration av',
    'bag.install': '📱 Lägg till på hemskärmen',
    'bag.reset': 'Börja om',
    'reset.title': 'Börja om?',
    'reset.text': 'Dina pengar, fynd och möbler försvinner då.',
    'reset.no': 'Nej, ångra', 'reset.yes': 'Ja, börja om',
    'install.title': 'På hemskärmen',
    'install.ios': '<b>iPhone:</b> tryck på dela-knappen <span class="kbd">⬆︎</span> i Safari och välj <b>Lägg till på hemskärmen</b>.',
    'install.android': '<b>Android:</b> tryck på <span class="kbd">⋮</span> i Chrome och välj <b>Lägg till på startskärmen</b>.',
    'install.after': 'Sedan startar spelet som en vanlig app, utan adressfält, och fungerar även utan internet.',
    'ok': 'Okej',
    'rotate': 'Vrid telefonen upprätt för att fortsätta spela',
    'update': 'Det finns en ny version. <b>Tryck här</b> för att uppdatera.',

    'find.flake': 'Guldflaga', 'find.grain': 'Guldkorn', 'find.nugget': 'Guldklimp', 'find.garnet': 'Granat',
    'find.quartz': 'Bergkristall', 'find.amethyst': 'Ametist', 'find.copper': 'Kopparmalm', 'find.magnetite': 'Magnetit',
    'find.fossil': 'Ortocerkalk', 'find.coin': 'Gammalt öre', 'find.bead': 'Vikingapärla', 'find.meteorite': 'Meteoritbit',

    'loc.adelfors': 'Ädelforsbäcken', 'loc.falun': 'Dalälven vid Falun', 'loc.lannavaara': 'Lannavaarabäcken', 'loc.kiruna': 'Fjällbäck vid Kiruna',
    'blurb.adelfors': 'En stilla skogsbäck bland granarna. Här letade folk efter guld redan för 300 år sedan.',
    'blurb.falun': 'En bred älv nära den gamla koppargruvan. Härifrån kommer den röda färgen på alla svenska stugor.',
    'blurb.lannavaara': 'Högt uppe i norr, bland björkarna. Det kalla vattnet gömmer fina korn.',
    'blurb.kiruna': 'En fjällbäck under norrskenet. Landets rikaste guld, och ibland något från rymden.',

    'pan.tin': 'Plåtpanna', 'pan.copper': 'Kopparpanna', 'pan.riffle': 'Räfflad panna', 'pan.master': 'Mästarpanna',
    'pdesc.tin': 'Din gamla, bucklade panna. Den fungerar fortfarande fint.',
    'pdesc.copper': 'Vaskar snabbare och mer stannar kvar.',
    'pdesc.riffle': 'Räfflorna håller kvar guldet medan sanden spolas bort.',
    'pdesc.master': 'Handgjord i Mora. Sveriges bästa vaskpanna.',
    'tool.sieve': 'Stort såll', 'tdesc.sieve': 'Sållningen går nästan dubbelt så fort.',
    'tool.loupe': 'Lupp', 'tdesc.loupe': 'I sista steget ser du guldet glittra tidigare under den svarta sanden.',

    'furn.rug': 'Trasmatta', 'furn.plant': 'Pelargon i fönstret', 'furn.curtains': 'Rutiga gardiner',
    'furn.chairs': 'Två trästolar', 'furn.table': 'Bord av furu', 'furn.catbed': 'Kattkorg till Kanelbulle',
    'furn.dalahorse': 'Röd dalahäst', 'furn.shelf': 'Vägghylla med burkar', 'furn.lamp': 'Varm läslampa',
    'furn.painting': 'Tavla med en älg', 'furn.advent': 'Adventsstjärna i fönstret', 'furn.bed': 'Säng med lapptäcke',
    'furn.books': 'Bokhylla', 'furn.wallpaper': 'Blommig tapet', 'furn.stove': 'Vit kakelugn', 'furn.clock': 'Moraklocka',

    'note.0': 'Grannen har ställt kanelbullar på trappan. De doftar kanel och kardemumma.',
    'note.1': 'Det ligger dimma över bäcken. Granarna står alldeles stilla.',
    'note.2': 'Kanelbulle har sovit på dina fötter hela natten.',
    'note.3': 'En älg tittade nyfiket in genom fönstret i morse.',
    'note.4': 'Det doftar kaffe och nyhugget trä. Dags för en lugn dag.',
    'note.5': 'Luften är klar och kall. Vattnet kommer att glittra fint i dag.',
    'note.6': 'På radion sjunger de en gammal folkvisa. Du nynnar med.',
    'note.7': 'En rödhake sitter på fönsterbrädan och tittar på dig.',
    'note.8': 'Du har sovit gott. Bäcken porlar redan utanför.',
    'note.9': 'Det ligger en lapp från guldsmeden: "Titta gärna in, jag har kaffe."',
  },

  en: {
    'meta.title': 'Lilla Guldbäcken – gold panning in Sweden',
    'meta.desc': 'A cosy gold panning game set in Sweden. Wash the gravel from the stream, find gold and turn an empty red cottage into a home.',
    'title.sub': 'A cosy gold panning game in Sweden',
    'title.play': 'Play',
    'title.continue': 'Continue',
    'title.tagline': 'No rush, no time limit. Just the stream, the gold and your little red cottage.',
    'title.foot': 'Your progress is saved on this device',
    'title.lang': 'Language',

    'letter.from': 'A letter from Aunt Britt',
    'letter.p1': 'Dear you,',
    'letter.p2': 'The little red cottage by the stream in Småland is yours now. It is still empty, but it has a good heart.',
    'letter.p3': 'Sometimes something glitters in the stream. Take my old pan and wash the gravel: shake it well, so the gold sinks to the bottom and the light sand washes away. The goldsmith in the village buys everything you find.',
    'letter.p4': 'And take good care of Kanelbulle, the cat. He has lived there longer than you.',
    'letter.sign': 'Hugs, Britt',
    'letter.go': 'To the stream',

    'tab.beek': 'Stream', 'tab.dorp': 'Village', 'tab.stuga': 'Cabin', 'tab.rugzak': 'Backpack',
    'top.dorp': 'Village', 'top.dorpSub': 'Byn · Småland',
    'top.stuga': 'Your stuga', 'top.stugaSub': 'Småland',
    'top.rugzak': 'Backpack', 'top.rugzakSub': 'Ryggsäck',
    'clock.day': 'Day {n}',

    'step.sieve': 'Sieve', 'step.soak': 'Clay', 'step.shake': 'Shake', 'step.tilt': 'Rinse', 'step.reveal': 'Gold',
    'ctl.scoop': '🪣 Scoop gravel into the sieve',
    'ctl.sleepNow': '🌙 Go home to sleep',
    'ctl.motionOn': '📱 Motion: on', 'ctl.motionOff': '📱 Motion: off',
    'ctl.sieve': '↔ Hold: shake the sieve',
    'ctl.stones': '🪨 Toss the stones',
    'ctl.knead': '✊ Hold: knead the clay',
    'ctl.mSettled': 'Gold settled', 'ctl.mSand': 'Light sand left',
    'ctl.shake': '↔ Shake', 'ctl.tilt': '⤴ Tilt',
    'ctl.lift': '👐 Lift the pan',
    'ctl.takeAll': '🧪 Suck up the visible gold',
    'pan.aria': 'Your gold pan. Swipe side to side to shake, swipe up to tilt and rinse, tap stones and clay.',
    'pan.empty': 'Empty pan',
    'pan.notStone': 'Not a stone! ',
    'pan.lost': '{name} washed away…',


    'toast.loss': '💧 Oops, something washed over the rim.',
    'toast.covered': 'There’s still sand on top.',
    'toast.newFind': '✨ New in your collection: <b>{name}</b>',
    'toast.evening': '🌅 The sun is setting behind the trees. Keep going a little longer or sleep in your cabin.',
    'toast.late': '🌙 It’s getting late. Kanelbulle is waiting for you at home.',
    'toast.welcome': '🚂 Welcome to <b>{name}</b> ({region}).',
    'toast.motionDenied': 'Your phone didn’t allow motion.',
    'toast.motionOn': '📱 Motion is on.',
    'toast.boughtPan': 'You now have a <b>{name}</b>!',
    'toast.usePan': 'Now using: {name}.',
    'toast.boughtTool': 'Bought: <b>{name}</b>.',
    'toast.furn': '🏡 <b>{name}</b> is now in your cabin.',
    'toast.sold': '🪙 Sold for <b>{amount}</b>',
    'toast.allDone': '🎉 Your cabin is complete. What a home!',

    'cat.1': 'Meow! 🐾', 'cat.2': 'Kanelbulle purrs happily.', 'cat.3': 'Kanelbulle watches a butterfly.', 'cat.4': 'Kanelbulle wants a piece of fish.', 'cat.5': 'Kanelbulle gives you a head bump.',

    'shop.guldsmed': 'Goldsmith', 'shop.jarn': 'Hardware', 'shop.snickare': 'Furniture', 'shop.station': 'Station',
    'shop.astrid': 'Astrid the goldsmith',
    'shop.astridHas': 'What did you find today? Let me have a look…',
    'shop.astridEmpty': 'Your pouch is empty. Go to the stream and come back with something nice!',
    'shop.rate': 'Gold price today',
    'shop.rateUp': 'Good time to sell gold!',
    'shop.rateDown': 'Low price. Maybe better tomorrow?',
    'shop.rateEven': 'An ordinary day.',
    'shop.sell': 'Sell',
    'shop.sellAll': 'Sell everything for {amount}',
    'shop.sven': 'Sven from the hardware store',
    'shop.svenSays': 'A good pan is half the job.',
    'shop.pans': 'Pans', 'shop.tools': 'Tools',
    'shop.inUse': 'In use', 'shop.use': 'Use', 'shop.have': 'Owned',
    'shop.bonus1': '+1 find per pan', 'shop.bonusN': '+{n} finds per pan',
    'shop.lars': 'Lars the carpenter',
    'shop.larsSays': 'All handmade from Swedish pine.',
    'shop.inStuga': 'In your cabin',
    'shop.stationName': 'The station',
    'shop.stationSays': 'The train takes you to new streams, further and further north.',
    'shop.here': 'You are here', 'shop.go': 'Travel here', 'shop.ticket': 'Ticket {amount}',

    'stuga.aria': 'Your room in the cabin',
    'stuga.m0': 'An empty little room with a cold floor.',
    'stuga.m1': 'It’s starting to look like something.',
    'stuga.m2': 'It’s getting really cosy in here. <i>Mysigt!</i>',
    'stuga.m3': 'Almost done. What’s still missing?',
    'stuga.m4': '🎉 Your cabin is complete. This is your home.',
    'stuga.mys': 'Cosiness <i>(mys)</i>',
    'stuga.sleep': '🌙 Sleep until morning',
    'stuga.shop': '🪑 To the carpenter',
    'sleep.day': 'Day {n}',
    'sleep.ok': 'Good morning!',

    'bag.pouch': 'In your pouch',
    'bag.value': 'Value at the goldsmith today: <b>{amount}</b>',
    'bag.empty': 'Nothing yet.',
    'bag.collection': 'Collection',
    'bag.unknown': 'Not found yet',
    'bag.days': 'Your days',
    'bag.sDays': 'Days in Sweden', 'bag.sPans': 'Pans washed', 'bag.sGold': 'Pieces of gold found', 'bag.sEarned': 'Earned at the goldsmith',
    'bag.settings': 'Settings',
    'bag.language': 'Language',
    'bag.soundOn': '🔊 Sound is on', 'bag.soundOff': '🔇 Sound is off',
    'bag.vibOn': '📳 Vibration is on', 'bag.vibOff': '📴 Vibration is off',
    'bag.install': '📱 Add to home screen',
    'bag.reset': 'Start over',
    'reset.title': 'Start over?',
    'reset.text': 'Your money, finds and furniture will be gone.',
    'reset.no': 'No, keep playing', 'reset.yes': 'Yes, start over',
    'install.title': 'On your home screen',
    'install.ios': '<b>iPhone:</b> in Safari, tap the share button <span class="kbd">⬆︎</span> and choose <b>Add to Home Screen</b>.',
    'install.android': '<b>Android:</b> in Chrome, tap <span class="kbd">⋮</span> and choose <b>Add to Home screen</b>.',
    'install.after': 'The game then starts like a normal app, without an address bar, and also works offline.',
    'ok': 'OK',
    'rotate': 'Turn your phone upright to keep playing',
    'update': 'A new version is available. <b>Tap here</b> to refresh.',

    'find.flake': 'Gold flake', 'find.grain': 'Gold grain', 'find.nugget': 'Gold nugget', 'find.garnet': 'Garnet',
    'find.quartz': 'Rock crystal', 'find.amethyst': 'Amethyst', 'find.copper': 'Copper ore', 'find.magnetite': 'Iron ore',
    'find.fossil': 'Orthoceras fossil', 'find.coin': 'Old öre coin', 'find.bead': 'Viking bead', 'find.meteorite': 'Meteorite fragment',

    'loc.adelfors': 'Ädelfors Stream', 'loc.falun': 'Dalälven near Falun', 'loc.lannavaara': 'Lannavaara Stream', 'loc.kiruna': 'Mountain stream near Kiruna',
    'blurb.adelfors': 'A quiet forest stream among the spruces. People were already searching for gold here 300 years ago.',
    'blurb.falun': 'A wide river near the old copper mine. The red paint on every Swedish cottage comes from here.',
    'blurb.lannavaara': 'High up north, among the birches. The cold water hides beautiful grains here.',
    'blurb.kiruna': 'A mountain stream under the northern lights. The richest gold in the country, and sometimes something from space.',

    'pan.tin': 'Tin pan', 'pan.copper': 'Copper pan', 'pan.riffle': 'Riffle pan', 'pan.master': 'Master pan',
    'pdesc.tin': 'Your old, dented pan. It still works just fine.',
    'pdesc.copper': 'Washes faster and more stays behind.',
    'pdesc.riffle': 'Riffles hold on to the gold while the sand washes away.',
    'pdesc.master': 'Handmade in Mora. The best pan in Sweden.',
    'tool.sieve': 'Large sieve', 'tdesc.sieve': 'Sieving goes almost twice as fast.',
    'tool.loupe': 'Loupe', 'tdesc.loupe': 'In the last step you see gold glitter sooner under the black sand.',

    'furn.rug': 'Striped rag rug', 'furn.plant': 'Geranium on the windowsill', 'furn.curtains': 'Checked curtains',
    'furn.chairs': 'Two wooden chairs', 'furn.table': 'Pine table', 'furn.catbed': 'Basket for Kanelbulle',
    'furn.dalahorse': 'Red Dala horse', 'furn.shelf': 'Wall shelf with jars', 'furn.lamp': 'Warm reading lamp',
    'furn.painting': 'Painting of a moose', 'furn.advent': 'Glowing star in the window', 'furn.bed': 'Bed with a patchwork quilt',
    'furn.books': 'Bookcase', 'furn.wallpaper': 'Flowery wallpaper', 'furn.stove': 'White tiled stove', 'furn.clock': 'Mora grandfather clock',

    'note.0': 'The neighbour left kanelbullar on your doorstep. They smell of cinnamon and cardamom.',
    'note.1': 'Mist hangs over the stream. The spruces stand perfectly still.',
    'note.2': 'Kanelbulle slept on your feet all night.',
    'note.3': 'A moose peeked curiously through the window this morning.',
    'note.4': 'It smells of coffee and fresh wood. Time for a calm day.',
    'note.5': 'The air is clear and cold. The water will sparkle nicely today.',
    'note.6': 'An old folk song is playing on the radio. You hum along.',
    'note.7': 'A robin sits on the windowsill and looks at you.',
    'note.8': 'You slept well. The stream is already babbling outside.',
    'note.9': 'There’s a note from the goldsmith: "Drop by any time, I have coffee."',
  },
};

function detect() {
  try {
    const saved = localStorage.getItem(LANG_KEY);
    if (saved && S[saved]) return saved;
  } catch { /* geen opslag */ }
  const nav = (navigator.languages || [navigator.language || 'en']).map((l) => String(l).toLowerCase());
  for (const l of nav) {
    if (l.startsWith('nl')) return 'nl';
    if (l.startsWith('sv')) return 'sv';
    if (l.startsWith('en')) return 'en';
  }
  return 'en';
}

let lang = detect();
const listeners = new Set();

export const getLang = () => lang;
export const locale = () => LANGS.find((l) => l.code === lang).locale;
export function hasSavedLang() {
  try { return !!localStorage.getItem(LANG_KEY); } catch { return false; }
}

export function setLang(code) {
  if (!S[code]) return;
  lang = code;
  try { localStorage.setItem(LANG_KEY, code); } catch { /* */ }
  applyDocument();
  listeners.forEach((fn) => fn(code));
}

export function onLangChange(fn) { listeners.add(fn); }

/** Vertaal een sleutel; {naam} wordt vervangen door vars.naam. */
export function t(key, vars) {
  let s = S[lang][key] ?? S.en[key] ?? S.nl[key] ?? key;
  if (vars) s = s.replace(/\{(\w+)\}/g, (m, k) => (vars[k] ?? m));
  return s;
}

export function applyDocument() {
  document.documentElement.lang = lang;
  document.title = t('meta.title');
  const d = document.querySelector('meta[name="description"]');
  if (d) d.setAttribute('content', t('meta.desc'));
}
