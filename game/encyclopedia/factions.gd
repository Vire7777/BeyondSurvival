extends RefCounted
## Read-only reference; this catalogue does not simulate factions.
const ENTRIES = [
  {
    "id": "circle",
    "names": {
      "fr": "Le Cercle",
      "en": "The Circle",
      "es": "El Círculo",
      "hu": "A Kör"
    },
    "kind": "public",
    "icon": "ui/relations",
    "description": {
      "fr": "Héritier du Cercle du Saiman, ce culte voit chaque vie comme une partie de l'Humus. Le partage, la communion et le retour volontaire à la matière sont au cœur de sa doctrine. La chaleur de l'accueil peut aussi rendre difficile le refus de la vie collective.",
      "en": "Descended from the Saiman's Circle, this faith sees every life as part of the Humus. Sharing, communion and voluntary return to matter are central to its doctrine. The warmth of its welcome may also make it difficult to refuse collective life.",
      "es": "Heredero del Círculo del Saiman, este culto considera cada vida parte del Humus. El compartir, la comunión y el retorno voluntario a la materia son centrales en su doctrina. La calidez de la acogida también puede dificultar el rechazo de la vida colectiva.",
      "hu": "A Saiman Körének örököse minden életet a Humusz részének tekint. A megosztás, a közösség és az anyagba való önkéntes visszatérés tanításának központi elemei. A befogadás melegsége megnehezítheti a közösségi élet visszautasítását."
    },
    "origin": "novel"
  },
  {
    "id": "ashWitnesses",
    "names": {
      "fr": "Les Témoins de la Cendre",
      "en": "Witnesses of the Ash",
      "es": "Testigos de la Ceniza",
      "hu": "A Hamu Tanúi"
    },
    "kind": "public",
    "icon": "profile_skills/learning",
    "description": {
      "fr": "Les Témoins préservent les noms des morts et des disparus pour résister à l'oubli. Ils consignent les témoignages, les accusations et les décès parfois absents des registres officiels. Leurs rites donnent une place au deuil, sans confondre souvenir et pardon.",
      "en": "The Witnesses preserve the names of the dead and missing to resist oblivion. They record testimony, accusations and deaths that official records may omit. Their rites give grief a place without confusing remembrance with forgiveness.",
      "es": "Los Testigos conservan los nombres de muertos y desaparecidos para resistir al olvido. Registran testimonios, acusaciones y muertes que pueden faltar en los archivos oficiales. Sus ritos dan espacio al duelo sin confundir el recuerdo con el perdón.",
      "hu": "A Tanúk megőrzik a halottak és eltűntek nevét, hogy ellenálljanak a feledésnek. Feljegyzik a vallomásokat, vádakat és a hivatalos nyilvántartásokból kimaradó haláleseteket. Szertartásaik helyet adnak a gyásznak, de az emlékezést nem azonosítják a megbocsátással."
    },
    "origin": "bastion"
  },
  {
    "id": "humListeners",
    "names": {
      "fr": "Les Auditeurs du Bourdon",
      "en": "Listeners of the Hum",
      "es": "Oyentes del Zumbido",
      "hu": "A Zúgás Hallgatói"
    },
    "kind": "public",
    "icon": "profile_skills/observation",
    "description": {
      "fr": "Les Auditeurs cherchent à comprendre les variations du Bourdon en observant ses rythmes et ses vibrations. Leurs rites privilégient le silence, l'écoute et la patience. Ils distinguent les signes observables des interprétations dictées par la peur : une vibration n'est pas nécessairement une prophétie.",
      "en": "The Listeners seek to understand changes in the Hum by observing its rhythms and vibrations. Their rites emphasise silence, listening and patience. They distinguish observable signs from interpretations driven by fear: a vibration need not be a prophecy.",
      "es": "Los Oyentes intentan comprender los cambios del Zumbido observando sus ritmos y vibraciones. Sus ritos privilegian el silencio, la escucha y la paciencia. Distinguen las señales observables de las interpretaciones dictadas por el miedo: una vibración no es necesariamente una profecía.",
      "hu": "A Hallgatók a Zúgás ritmusát és rezgéseit figyelve igyekeznek megérteni változásait. Szertartásaikban a csend, a figyelem és a türelem a fontos. Megkülönböztetik a megfigyelhető jeleket a félelem szülte értelmezésektől: a rezgés nem feltétlenül jóslat."
    },
    "origin": "bastion"
  },
  {
    "id": "lastFlame",
    "names": {
      "fr": "La Fraternité de la Dernière Flamme",
      "en": "Brotherhood of the Last Flame",
      "es": "Hermandad de la Última Llama",
      "hu": "Az Utolsó Láng Testvérisége"
    },
    "kind": "public",
    "icon": "profile_skills/fire_handling",
    "description": {
      "fr": "La Fraternité considère le feu comme la frontière qui maintient les humains en vie face à la Mort blanche. Le combustible a valeur de relique et la maîtrise du feu est une discipline, non une invitation à tout brûler. Elle est distincte des Brûleurs, même si certains anciens Brûleurs la fréquentent.",
      "en": "The Brotherhood regards fire as the boundary that keeps humans alive against the White Death. Fuel is treated as a relic, and mastery of fire as a discipline, not an invitation to burn everything. It is distinct from the Burners, although some former Burners attend it.",
      "es": "La Hermandad considera el fuego la frontera que mantiene vivos a los humanos frente a la Muerte Blanca. El combustible tiene valor de reliquia y el dominio del fuego es una disciplina, no una invitación a quemarlo todo. Es distinta de los Quemadores, aunque algunos antiguos Quemadores la frecuentan.",
      "hu": "A Testvériség a tüzet az emberi életet a Fehér Haláltól védő határnak tekinti. A tüzelőanyag ereklye, a tűz uralása pedig fegyelem, nem minden elégetésére szóló felhívás. Különbözik az Égetőktől, bár egyes egykori Égetők is látogatják."
    },
    "origin": "bastion"
  },
  {
    "id": "patientRoot",
    "names": {
      "fr": "La Racine patiente",
      "en": "The Patient Root",
      "es": "La Raíz Paciente",
      "hu": "A Türelmes Gyökér"
    },
    "kind": "secret",
    "icon": "profile_skills/mycology",
    "description": {
      "fr": "La Racine patiente n’attend pas seulement la fin de l’humanité. Elle affaiblit la nourriture, la chaleur, les registres et les machines afin que le Bastion s’effondre de l’intérieur et que le mycélium reprenne les restes.",
      "en": "The Patient Root does not merely await humanity's end. It weakens food, heat, records and machinery so that the Bastion will fail from inside and the mycelium can reclaim what remains.",
      "es": "La Raíz Paciente no espera pasivamente el fin de la humanidad. Debilita los alimentos, el calor, los registros y las máquinas para que el Bastión se derrumbe desde dentro y el micelio recupere lo que quede.",
      "hu": "A Türelmes Gyökér nem csupán várja az emberiség végét. Meggyengíti az élelmet, a hőt, a nyilvántartásokat és a gépeket, hogy a Bástya belülről omoljon össze, és a micélium visszavegye a maradékot."
    },
    "origin": "bastion"
  },
  {
    "id": "council",
    "names": {
      "fr": "Le Conseil",
      "en": "The Council",
      "es": "El Consejo",
      "hu": "A Tanács"
    },
    "kind": "political",
    "icon": "institutions/council",
    "description": {
      "fr": "Le Conseil constitue le pouvoir politique et administratif du Bastion. Il compte sept sièges. Ses membres délibèrent et votent les décisions qui touchent les réserves, le travail et la vie des habitants. Ses bureaux administrent logements, registres, permis, audiences et enquêtes. Le statut et les rapports d'influence pèsent sur son fonctionnement.",
      "en": "The Council is the Bastion's political and administrative authority. It has seven seats. Its members deliberate and vote on decisions affecting reserves, work and residents' lives. Its offices administer housing, records, permits, hearings and investigations. Status and influence shape its workings.",
      "es": "El Consejo es la autoridad política y administrativa del Bastión. Sus siete escaños deliberan y votan decisiones que afectan a las reservas, el trabajo y la vida de los habitantes. Sus oficinas administran viviendas, registros, permisos, audiencias e investigaciones. El estatus y la influencia condicionan su funcionamiento.",
      "hu": "A Tanács a Bástya politikai és közigazgatási hatalma. Hét tagja tanácskozik és szavaz a készleteket, a munkát és a lakók életét érintő döntésekről. Hivatalai a lakhatással, nyilvántartásokkal, engedélyekkel, meghallgatásokkal és nyomozásokkal foglalkoznak. Működését a rang és a befolyás alakítja."
    },
    "origin": "bastion"
  },
  {
    "id": "underworld",
    "names": {
      "fr": "La Pègre (Mafia)",
      "en": "The Underworld (Mafia)",
      "es": "El hampa (Mafia)",
      "hu": "Az alvilág (maffia)"
    },
    "kind": "criminal",
    "icon": "institutions/lower",
    "description": {
      "fr": "Le réseau de l'ombre exerce son pouvoir dans les Bas Quartiers et au-delà. Organisé autour d'un parrain, de lieutenants et de membres aux grades distincts, il vit des affaires clandestines, de l'extorsion et du recel. Il peut aussi protéger ou aider des foyers. L'argent, la peur, les relations et la loyauté font tenir cette organisation, dont les intérêts croisent parfois ceux du Conseil.",
      "en": "The shadow network exercises power in the Lower District and beyond. Organised around a boss, lieutenants and members of different ranks, it thrives on clandestine business, extortion and fencing stolen goods. It can also protect or assist households. Money, fear, relationships and loyalty bind the organisation, whose interests may intersect with the Council's.",
      "es": "La red clandestina ejerce su poder en los Barrios Bajos y más allá. Organizada en torno a un padrino, lugartenientes y miembros de distintos rangos, vive de negocios clandestinos, extorsión y receptación. También puede proteger o ayudar a hogares. El dinero, el miedo, las relaciones y la lealtad sostienen una organización cuyos intereses pueden cruzarse con los del Consejo.",
      "hu": "Az árnyékhálózat az Alsó Negyedben és azon túl gyakorol hatalmat. Egy keresztapa, helyettesek és különböző rangú tagok köré szerveződik; titkos üzletekből, zsarolásból és orgazdaságból él. Családokat is védhet vagy segíthet. A szervezetet a pénz, a félelem, a kapcsolatok és a hűség tartja össze; érdekei keresztezhetik a Tanácséit."
    },
    "origin": "bastion"
  },
  {
    "id": "burners",
    "names": {
      "fr": "Les Brûleurs",
      "en": "The Burners",
      "es": "Los Quemadores",
      "hu": "Az Égetők"
    },
    "kind": "external",
    "icon": "profile/former_burner",
    "description": {
      "fr": "Les Brûleurs forment une faction humaine armée, distincte des cultes. Leur domination repose sur le feu, la contrainte et le tribut exigé des communautés. Ces exigences affectent les réserves du Bastion et alimentent les tensions entre ses quartiers. Ils ne constituent ni une espèce du bestiaire ni la Fraternité de la Dernière Flamme.",
      "en": "The Burners are an armed human faction, distinct from religious cults. Their power rests on fire, coercion and tribute demanded from communities. These demands affect the Bastion's reserves and fuel tensions between districts. They are neither a bestiary species nor the Brotherhood of the Last Flame.",
      "es": "Los Quemadores son una facción humana armada, distinta de los cultos. Su poder se basa en el fuego, la coacción y el tributo exigido a las comunidades. Estas exigencias afectan a las reservas del Bastión y alimentan las tensiones entre barrios. No son una especie del bestiario ni la Hermandad de la Última Llama.",
      "hu": "Az Égetők fegyveres emberi frakciót alkotnak, amely különbözik a vallási csoportoktól. Hatalmuk a tűzön, a kényszeren és a közösségektől követelt sarcon alapul. A sarc a Bástya készleteit terheli és feszültséget szít a negyedek között. Nem bestiáriumi faj, és nem az Utolsó Láng Testvérisége."
    },
    "origin": "novel"
  }
]

const UI = {
  "fr": {
    "Lieux": "Lieux",
    "Factions": "Factions",
    "Croyances et pouvoirs": "Croyances et pouvoirs",
    "Cultes publics": "Cultes publics",
    "Culte clandestin": "Culte clandestin",
    "Pouvoir politique": "Pouvoir politique",
    "Réseau clandestin": "Réseau clandestin",
    "Faction extérieure": "Faction extérieure",
    "Romans SOUPIR et The Bastion": "Romans SOUPIR et The Bastion",
    "The Bastion": "The Bastion",
    "Les cultes, les institutions politiques et les réseaux qui façonnent le Bastion. Certaines fiches révèlent des organisations secrètes.": "Les cultes, les institutions politiques et les réseaux qui façonnent le Bastion. Certaines fiches révèlent des organisations secrètes.",
    "Consulter les objets, professions, compétences, lieux, factions, formes de vie et les trois romans.": "Consulter les objets, professions, compétences, lieux, factions, formes de vie et les trois romans."
  },
  "en": {
    "Lieux": "Places",
    "Factions": "Factions",
    "Croyances et pouvoirs": "Beliefs and powers",
    "Cultes publics": "Public faiths",
    "Culte clandestin": "Clandestine cult",
    "Pouvoir politique": "Political authority",
    "Réseau clandestin": "Clandestine network",
    "Faction extérieure": "External faction",
    "Romans SOUPIR et The Bastion": "SOUPIR novels and The Bastion",
    "The Bastion": "The Bastion",
    "Les cultes, les institutions politiques et les réseaux qui façonnent le Bastion. Certaines fiches révèlent des organisations secrètes.": "Faiths, political institutions and networks that shape the Bastion. Some entries reveal secret organisations.",
    "Consulter les objets, professions, compétences, lieux, factions, formes de vie et les trois romans.": "Browse items, professions, skills, places, factions, life forms and the three novels."
  },
  "es": {
    "Lieux": "Lugares",
    "Factions": "Facciones",
    "Croyances et pouvoirs": "Creencias y poderes",
    "Cultes publics": "Cultos públicos",
    "Culte clandestin": "Culto clandestino",
    "Pouvoir politique": "Poder político",
    "Réseau clandestin": "Red clandestina",
    "Faction extérieure": "Facción exterior",
    "Romans SOUPIR et The Bastion": "Novelas SOUPIR y The Bastion",
    "The Bastion": "The Bastion",
    "Les cultes, les institutions politiques et les réseaux qui façonnent le Bastion. Certaines fiches révèlent des organisations secrètes.": "Cultos, instituciones políticas y redes que dan forma al Bastión. Algunas fichas revelan organizaciones secretas.",
    "Consulter les objets, professions, compétences, lieux, factions, formes de vie et les trois romans.": "Consulta objetos, profesiones, habilidades, lugares, facciones, formas de vida y las tres novelas."
  },
  "hu": {
    "Lieux": "Helyszínek",
    "Factions": "Frakciók",
    "Croyances et pouvoirs": "Hitek és hatalmak",
    "Cultes publics": "Nyilvános vallások",
    "Culte clandestin": "Titkos kultusz",
    "Pouvoir politique": "Politikai hatalom",
    "Réseau clandestin": "Titkos hálózat",
    "Faction extérieure": "Külső frakció",
    "Romans SOUPIR et The Bastion": "SOUPIR-regények és The Bastion",
    "The Bastion": "The Bastion",
    "Les cultes, les institutions politiques et les réseaux qui façonnent le Bastion. Certaines fiches révèlent des organisations secrètes.": "A Bástyát alakító vallások, politikai intézmények és hálózatok. Egyes szócikkek titkos szervezeteket fednek fel.",
    "Consulter les objets, professions, compétences, lieux, factions, formes de vie et les trois romans.": "Tárgyak, szakmák, képességek, helyszínek, frakciók, életformák és a három regény."
  }
}

const KINDS = {
  "public": "Cultes publics",
  "secret": "Culte clandestin",
  "political": "Pouvoir politique",
  "criminal": "Réseau clandestin",
  "external": "Faction extérieure"
}
