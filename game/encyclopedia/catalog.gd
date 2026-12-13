extends RefCounted
## Offline reference catalogue, extracted from The Bastion v0.3.66.
const Locale = preload("res://presentation/localization.gd")
const CREATURES = [
  {
    "id": "white_death",
    "names": {
      "fr": "Mort blanche — Mycélium",
      "en": "White Death — Mycelium",
      "es": "Muerte Blanca — Micelio",
      "hu": "Fehér Halál — Micélium"
    },
    "description": {
      "fr": "Réseau vivant omniprésent, et non animal isolé. Il s’étend sous forme de filaments et de plaques pâles sur le sol, les arbres et les ruines, parfois à peine visibles sous les cendres. Même arraché, brossé ou brûlé, il peut revenir jusque sur les parois des bastions. Les Rondes sont des productions de ce réseau ; le Bourdon est sa vibration permanente.",
      "en": "A ubiquitous living network, not an individual animal. It spreads as filaments and pale patches across soil, trees and ruins, sometimes barely visible under ash. Even when torn out, scrubbed or burned, it can return to the walls of bastions. Rondes are growths of this network; the Hum is its constant vibration.",
      "es": "Red viva omnipresente, no un animal aislado. Se extiende como filamentos y placas pálidas sobre el suelo, los árboles y las ruinas, a veces apenas visibles bajo la ceniza. Incluso arrancada, cepillada o quemada, puede volver a los muros de los bastiones. Las Rondes son crecimientos de esta red; el Zumbido es su vibración constante.",
      "hu": "Mindenütt jelen lévő élő hálózat, nem önálló állat. Fonalként és halvány foltokként terjed a talajon, fákon és romokon, olykor alig láthatóan a hamu alatt. Kitépés, lekefélés vagy elégetés után is visszatérhet a bastionok falaira. A Rondék e hálózat kinövései; a Zúgás annak állandó rezgése."
    },
    "habitat": {
      "fr": "Terres cendrées, forêts, ruines, parois ; jusque dans les bastions.",
      "en": "Ashlands, forests, ruins, walls; even inside bastions.",
      "es": "Tierras de ceniza, bosques, ruinas, muros; incluso dentro de los bastiones.",
      "hu": "Hamus vidékek, erdők, romok, falak; még a bastionok belsejében is."
    },
    "source": "novels",
    "art": "approved",
    "image": "res://encyclopedia/creatures/white_death.webp"
  },
  {
    "id": "ronde",
    "names": {
      "fr": "Rondes",
      "en": "Rondes",
      "es": "Rondes",
      "hu": "Rondes"
    },
    "description": {
      "fr": "Excroissances organiques du réseau mycélien, souvent sphériques, à membrane vivante. Elles pulsent, gonflent et peuvent éclater en projetant du fluide corrosif. Leur chair est une ressource alimentaire précieuse, mais leur récolte est dangereuse. Les petites Rondes peuvent émettre un signal qui attire les formes de vie sensibles au Bourdon.",
      "en": "Organic growths of the mycelial network, often spherical, with a living membrane. They pulse, swell and can burst, releasing corrosive fluid. Their flesh is a valuable food resource, but harvesting is dangerous. Little Rondes can emit a signal that attracts life forms sensitive to the Hum.",
      "es": "Crecimientos orgánicos de la red micelial, a menudo esféricos, con una membrana viva. Palpitan, se hinchan y pueden estallar, liberando líquido corrosivo. Su carne es un alimento valioso, pero recolectarla es peligroso. Las pequeñas Rondes pueden emitir una señal que atrae a las formas de vida sensibles al Zumbido.",
      "hu": "A micéliumhálózat gyakran gömb alakú, élő hártyával borított szerves kinövései. Lüktetnek, megduzzadnak és felrobbanhatnak, maró folyadékot lövellve ki. Húsuk értékes táplálék, de begyűjtésük veszélyes. A kis Rondék jelet adhatnak, amely vonzza a Zúgásra érzékeny életformákat."
    },
    "habitat": {
      "fr": "Champs de Rondes ; marais dans Haven.",
      "en": "Ronde fields; marshes in Haven.",
      "es": "Campos de Rondes; pantanos en Haven.",
      "hu": "Ronde-mezők; mocsarak a Havenben."
    },
    "source": "novels",
    "art": "approved",
    "image": "res://encyclopedia/creatures/ronde.webp"
  },
  {
    "id": "ronde_beetles",
    "names": {
      "fr": "Scarabées des Rondes",
      "en": "Ronde beetles",
      "es": "Escarabajos de las Rondes",
      "hu": "Ronde-bogarak"
    },
    "description": {
      "fr": "Minuscules insectes noirs et orange, brillants, qui se déplacent en colonnes, en nappes et en essaims immenses. Ils envahissent les Rondes, percent leur membrane, s’introduisent dans leurs replis et les dévorent de l’intérieur. Ils peuvent les vider sans détonation ou provoquer une guerre biologique autour d’elles. « Scarabées des Rondes » est un nom descriptif ; l’illustration est un gros plan sans échelle.",
      "en": "Tiny, shiny black-and-orange insects that move in streams, sheets and immense swarms. They invade Rondes, pierce their membranes, enter their folds and devour them from within. They can drain them without detonation or trigger a biological war around them. “Ronde beetles” is a descriptive name; the illustration is a close-up without scale.",
      "es": "Insectos diminutos, brillantes, negros y naranjas que se desplazan en columnas, masas y enormes enjambres. Invaden las Rondes, perforan su membrana, penetran en sus pliegues y las devoran desde dentro. Pueden vaciarlas sin detonación o desencadenar una guerra biológica a su alrededor. «Escarabajos de las Rondes» es un nombre descriptivo; la imagen es un primer plano sin escala.",
      "hu": "Apró, fényes fekete-narancssárga rovarok, amelyek sorokban, tömeges rétegekben és hatalmas rajokban mozognak. Ellepik a Rondékat, átfúrják hártyájukat, behatolnak redőikbe és belülről felfalják őket. Robbanás nélkül kiüríthetik őket, vagy biológiai háborút robbanthatnak ki körülöttük. A „Ronde-bogarak” leíró név; a kép méretarány nélküli közelkép."
    },
    "habitat": {
      "fr": "Ruines urbaines, notamment galeries et bâtiments envahis par les Rondes.",
      "en": "Urban ruins, especially galleries and buildings infested with Rondes.",
      "es": "Ruinas urbanas, especialmente galerías y edificios invadidos por Rondes.",
      "hu": "Városi romok, különösen Rondékkal ellepett csarnokok és épületek."
    },
    "source": "novels",
    "art": "approved",
    "image": "res://encyclopedia/creatures/ronde_beetles.webp"
  },
  {
    "id": "crocheuse",
    "names": {
      "fr": "Crocheuses",
      "en": "Crocheuses",
      "es": "Crocheuses",
      "hu": "Crocheuses"
    },
    "description": {
      "fr": "Prédateurs tentaculaires associés au réseau, allongés comme des serpents sans tête ni yeux, couverts d’écailles jaunes, noires et rouges. Leurs corps effilés rampent et ondulent au ras du sol à grande vitesse ; leurs filaments fouettent l’air et saisissent leurs proies. Elles peuvent se dissimuler dans le bois ou surgir des fissures. Leur attaque est extrêmement dangereuse.",
      "en": "Tentacular predators associated with the network, elongated like headless, eyeless snakes and covered in yellow, black and red scales. Their tapered bodies slither and undulate rapidly along the ground; their filaments whip through the air and seize prey. They can hide in wood or erupt from cracks. Their attacks are extremely dangerous.",
      "es": "Depredadores tentaculares asociados a la red, alargados como serpientes sin cabeza ni ojos y cubiertos de escamas amarillas, negras y rojas. Sus cuerpos ahusados reptan y ondulan rápidamente a ras del suelo; sus filamentos azotan el aire y atrapan a sus presas. Pueden ocultarse en la madera o surgir de grietas. Sus ataques son extremadamente peligrosos.",
      "hu": "A hálózathoz kötődő csápszerű ragadozók, fej és szem nélküli kígyóra emlékeztető, sárga, fekete és vörös pikkelyekkel borított testtel. Elvékonyodó testük nagy sebességgel kúszik és hullámzik a talajon; fonalaik a levegőbe csapnak és megragadják zsákmányukat. A fában rejtőzhetnek vagy repedésekből törhetnek elő. Támadásuk rendkívül veszélyes."
    },
    "habitat": {
      "fr": "Forêts, lisières, fissures des ruines et abords des Rondes.",
      "en": "Forests, forest edges, cracks in ruins and areas near Rondes.",
      "es": "Bosques, lindes, grietas de las ruinas y alrededores de las Rondes.",
      "hu": "Erdők, erdőszélek, romok repedései és a Rondék környéke."
    },
    "source": "novels",
    "art": "approved",
    "image": "res://encyclopedia/creatures/crocheuse.webp"
  },
  {
    "id": "ignifere",
    "names": {
      "fr": "Ignifères",
      "en": "Ignifères",
      "es": "Igníferos",
      "hu": "Ignifères"
    },
    "description": {
      "fr": "Animaux de la taille d’une paume, proches de petits lézards à longue queue ; ils s’immobilisent puis avancent par bonds ou accélérations brusques. Attirés par la chaleur, ils peuvent se rassembler massivement et s’agripper à la peau et aux vêtements, devenant mortels.",
      "en": "Palm-sized, long-tailed lizard-like animals. They freeze and move in sudden bursts. Drawn to heat, they can gather in large numbers, cling to skin and clothing and become lethal.",
      "es": "Animales del tamaño de una palma, parecidos a lagartos de cola larga. Se inmovilizan y avanzan a saltos. Atraídos por el calor, pueden reunirse en masa, aferrarse a piel y ropa y resultar mortales.",
      "hu": "Tenyérnyi, hosszú farkú gyíkszerű állatok. Megdermednek, majd hirtelen megindulnak. A hő vonzza őket; tömegesen gyűlhetnek össze, a bőrbe és ruhába kapaszkodhatnak, és halálosak lehetnek."
    },
    "habitat": {
      "fr": "Pierres chauffées, zones brûlées, mines et foyers.",
      "en": "Heated rocks, burnt terrain, mines and fires.",
      "es": "Rocas calientes, zonas quemadas, minas y fuegos.",
      "hu": "Felhevült kövek, kiégett területek, bányák és tüzek."
    },
    "source": "novels",
    "art": "approved",
    "image": "res://encyclopedia/creatures/ignifere.webp"
  },
  {
    "id": "cendrier",
    "names": {
      "fr": "Cendriers",
      "en": "Cendriers",
      "es": "Cendriers",
      "hu": "Cendriers"
    },
    "description": {
      "fr": "Créatures allongées et segmentées, semblables à des phasmes : immobiles, elles se confondent avec les brindilles mortes et les cendres. Certaines avancent presque imperceptiblement, attirées par la chaleur, le souffle ou le sang. Elles s’accrochent à la peau et infligent une morsure vive et douloureuse.",
      "en": "Slender, segmented, stick-insect-like creatures. When motionless they blend with dead twigs and ash. Some move almost imperceptibly, drawn by warmth, breath or blood. They cling to skin and inflict a sharp, painful bite.",
      "es": "Criaturas alargadas y segmentadas, parecidas a insectos palo. Inmóviles se confunden con las ramitas muertas y la ceniza. Algunas avanzan casi imperceptiblemente, atraídas por el calor, el aliento o la sangre. Se aferran a la piel y provocan una mordedura aguda y dolorosa.",
      "hu": "Megnyúlt, szelvényezett, botsáskára emlékeztető lények. Mozdulatlanul beleolvadnak a száraz gallyakba és a hamuba. Egyesek szinte észrevétlenül közelednek, vonzza őket a meleg, a lehelet vagy a vér. A bőrbe kapaszkodnak, éles, fájdalmas harapást okozva."
    },
    "habitat": {
      "fr": "Collines, montagnes, terrains brûlés, mines abandonnées.",
      "en": "Hills, mountains, burnt terrain, abandoned mines.",
      "es": "Colinas, montañas, terreno quemado, minas abandonadas.",
      "hu": "Dombok, hegyek, kiégett terep, elhagyott bányák."
    },
    "source": "novels",
    "art": "approved",
    "image": "res://encyclopedia/creatures/cendrier.webp"
  },
  {
    "id": "verrier",
    "names": {
      "fr": "Verriers",
      "en": "Verriers",
      "es": "Verriers",
      "hu": "Verriers"
    },
    "description": {
      "fr": "Organismes gélatineux translucides, très faiblement lumineux, adhérant aux parois ; l’intérieur montre des structures et de petits insectes lentement intégrés. Leur beauté silencieuse est une rencontre en soi, pas une menace automatique.",
      "en": "Translucent gelatinous organisms, faintly luminous and attached to rock walls. Internal structures and small insects being slowly absorbed can be seen. Their quiet beauty does not imply an automatic threat.",
      "es": "Organismos gelatinosos translúcidos, débilmente luminosos y adheridos a las paredes. Se ven estructuras internas y pequeños insectos que absorben lentamente. Su belleza silenciosa no implica una amenaza automática.",
      "hu": "Áttetsző, kocsonyás, halványan világító, sziklafalakhoz tapadó élőlények. Belső szerkezetük és a lassan beolvadó apró rovarok láthatók. Csendes szépségük nem jelent szükségszerű fenyegetést."
    },
    "habitat": {
      "fr": "Parois et abris rocheux.",
      "en": "Rock walls and shelters.",
      "es": "Paredes y refugios rocosos.",
      "hu": "Sziklafalak és sziklamenedékek."
    },
    "source": "novels",
    "art": "approved",
    "image": "res://encyclopedia/creatures/verrier.webp"
  },
  {
    "id": "mange_douce",
    "names": {
      "fr": "Mange-Douce",
      "en": "Mange-Douce",
      "es": "Mange-Douce",
      "hu": "Mange-Douce"
    },
    "description": {
      "fr": "Masse molle, jaunâtre, qui attire et apaise sa proie par une sensation trompeuse ; la lourdeur puis la paralysie s’installent avant la digestion. Elle n’est ni une drogue, ni une ressource de commerce ordinaire.",
      "en": "A soft yellowish living mass. Its deceptive attraction calms prey, then causes heaviness, paralysis and digestion. It is not a drug or an ordinary trade resource.",
      "es": "Masa viva, blanda y amarillenta. Su atracción engañosa calma a la presa, provoca pesadez y parálisis y acaba digiriéndola. No es una droga ni un recurso comercial común.",
      "hu": "Puha, sárgás élő tömeg. Megtévesztő vonzereje megnyugtatja a zsákmányt, majd elnehezülést, bénulást és emésztést okoz. Nem drog és nem közönséges áru."
    },
    "habitat": {
      "fr": "Extérieur ; plaine, forêts et marais dans Haven.",
      "en": "Outside; plains, forests and marshes in Haven.",
      "es": "Exterior; llanuras, bosques y pantanos en Haven.",
      "hu": "Külvilág; síkságok, erdők és mocsarak a Havenben."
    },
    "source": "novels",
    "art": "approved",
    "image": "res://encyclopedia/creatures/mange_douce.webp"
  },
  {
    "id": "voilard",
    "names": {
      "fr": "Voilards",
      "en": "Voilards",
      "es": "Voilards",
      "hu": "Voilards"
    },
    "description": {
      "fr": "Petit mammifère gris cendré capable de planer d’un arbre à l’autre grâce à une membrane tendue entre ses membres. Il peut constituer du petit gibier ; sa peau est utilisée dans Haven pour confectionner des couvertures. Les détails de son comportement et de sa biologie restent peu connus.",
      "en": "A small ash-grey mammal able to glide from tree to tree using a membrane stretched between its limbs. It can be hunted as small game; its hide is used to make blankets in Haven. Details of its behaviour and biology remain little known.",
      "es": "Pequeño mamífero gris ceniza capaz de planear de un árbol a otro mediante una membrana entre sus extremidades. Puede ser una pieza de caza menor; su piel se utiliza para hacer mantas en Haven. Se conocen pocos detalles de su conducta y biología.",
      "hu": "Apró hamuszürke emlős, amely végtagjai közötti hártyával fáról fára siklik. Apróvadként vadászható; a Havenben bőréből takaró készülhet. Viselkedésének és biológiájának részletei kevéssé ismertek."
    },
    "habitat": {
      "fr": "Arbres, lisières et collines.",
      "en": "Trees, forest edges and hills.",
      "es": "Árboles, lindes y colinas.",
      "hu": "Fák, erdőszélek és dombok."
    },
    "source": "bastion",
    "art": "working",
    "image": "res://encyclopedia/creatures/voilard.webp"
  },
  {
    "id": "insects",
    "names": {
      "fr": "Insectes d’élevage",
      "en": "Farmed insects",
      "es": "Insectos de cría",
      "hu": "Tenyésztett rovarok"
    },
    "description": {
      "fr": "Insectes élevés dans les centres du Bastion pour nourrir les habitants. Les larves et insectes sont transformés notamment en farine, pâtée ou barres de protéines. Il s’agit d’un ensemble d’espèces d’élevage, et non d’une espèce unique ni des scarabées sauvages qui dévorent les Rondes.",
      "en": "Insects raised in Bastion breeding centres to feed the inhabitants. Larvae and insects are processed into flour, mash or protein bars. This is a group of farmed species, not one individual species or the wild beetles that devour Rondes.",
      "es": "Insectos criados en los centros del Bastión para alimentar a sus habitantes. Las larvas y los insectos se transforman en harina, pasta o barritas proteicas. Se trata de un conjunto de especies de cría, no de una sola especie ni de los escarabajos silvestres que devoran las Rondes.",
      "hu": "A Bastion tenyésztőközpontjaiban a lakosság élelmezésére tartott rovarok. A lárvákat és rovarokat többek között lisztté, péppé vagy fehérjeszeletté dolgozzák fel. Ez tenyésztett fajok csoportja, nem egyetlen faj, és nem azonos a Rondékat felfaló vad bogarakkal."
    },
    "habitat": {
      "fr": "Élevages du Bastion.",
      "en": "Bastion insect farms.",
      "es": "Criaderos del Bastion.",
      "hu": "A Bastion rovartelepei."
    },
    "source": "novels",
    "art": "approved",
    "image": "res://encyclopedia/creatures/insects.webp"
  },
  {
    "id": "soot_viper",
    "names": {
      "fr": "Vipère de suie",
      "en": "Vipère de suie",
      "es": "Vipère de suie",
      "hu": "Vipère de suie"
    },
    "description": {
      "fr": "Danger potentiel dans les biomes de Haven. Le nom et les habitats sont attestés ; ni l’anatomie, ni le venin, ni le comportement individuel ne sont décrits.",
      "en": "A potential terrain hazard in Haven. The name and habitats are established; anatomy, venom and individual behaviour are not described.",
      "es": "Peligro potencial del terreno en Haven. Se conocen el nombre y los hábitats; no se describen anatomía, veneno ni comportamiento individual.",
      "hu": "Lehetséges terepveszély a Havenben. Neve és élőhelyei ismertek; anatómiája, mérge és egyedi viselkedése nincs leírva."
    },
    "habitat": {
      "fr": "Plaine, colline (rare), forêt, marais.",
      "en": "Plains, hills (rare), forest, marshes.",
      "es": "Llanura, colina (rara), bosque, pantano.",
      "hu": "Síkság, domb (ritka), erdő, mocsár."
    },
    "source": "haven",
    "art": "approved",
    "image": "res://encyclopedia/creatures/soot_viper.webp"
  },
  {
    "id": "saw_winged_locusts",
    "names": {
      "fr": "Criquets aux ailes dentelées",
      "en": "Criquets aux ailes dentelées",
      "es": "Criquets aux ailes dentelées",
      "hu": "Criquets aux ailes dentelées"
    },
    "description": {
      "fr": "Insectes nommés d’après leurs ailes dentelées. Dans Haven, une exposition prolongée en plaine peut entraîner des pertes de vivres. Les autres détails anatomiques ne sont pas établis.",
      "en": "Insects named for their serrated wings. In Haven, prolonged exposure in the plains can cause losses of food supplies. Other anatomical details are not established.",
      "es": "Insectos llamados así por sus alas dentadas. En Haven, una exposición prolongada en la llanura puede causar pérdidas de víveres. No se conocen otros detalles anatómicos.",
      "hu": "Fűrészes szárnyukról elnevezett rovarok. A Havenben a síkságon való tartós kitettség élelmiszer-veszteséget okozhat. További anatómiai részletek nem ismertek."
    },
    "habitat": {
      "fr": "Plaine.",
      "en": "Plains.",
      "es": "Llanura.",
      "hu": "Síkság."
    },
    "source": "haven",
    "art": "approved",
    "image": "res://encyclopedia/creatures/saw_winged_locusts.webp"
  },
  {
    "id": "glass_flowers",
    "names": {
      "fr": "Fleurs de verre",
      "en": "Fleurs de verre",
      "es": "Fleurs de verre",
      "hu": "Fleurs de verre"
    },
    "description": {
      "fr": "Dangers de terrain nommés dans Haven, distincts des Verriers. Leur nature exacte et leur comportement ne sont pas établis.",
      "en": "Named terrain hazards in Haven, distinct from Verriers. Their exact nature and behaviour are not established.",
      "es": "Peligros del terreno mencionados en Haven, distintos de los Verriers. No se conocen su naturaleza exacta ni su comportamiento.",
      "hu": "A Havenben említett terepveszélyek, nem azonosak a Verrierekkel. Pontos természetük és viselkedésük nem ismert."
    },
    "habitat": {
      "fr": "Plaine, colline, plaine brûlée (occasionnel).",
      "en": "Plains, hills, burnt plains (occasional).",
      "es": "Llanura, colina, llanura quemada (ocasional).",
      "hu": "Síkság, domb, kiégett síkság (alkalmanként)."
    },
    "source": "haven",
    "art": "approved",
    "image": "res://encyclopedia/creatures/glass_flowers.webp"
  },
  {
    "id": "smoke_hornets",
    "names": {
      "fr": "Frelons-fumée",
      "en": "Frelons-fumée",
      "es": "Frelons-fumée",
      "hu": "Frelons-fumée"
    },
    "description": {
      "fr": "Insectes signalés comme dangers en colline et en montagne dans Haven. Leur biologie et leur relation à la fumée ne sont pas documentées.",
      "en": "Insects named as hazards in hills and mountains in Haven. Their relationship to smoke and their biology remain undocumented.",
      "es": "Insectos citados como peligros en colinas y montañas de Haven. Su relación con el humo y su biología no están documentadas.",
      "hu": "A Haven domb- és hegyvidékein veszélyként említett rovarok. A füsttel való kapcsolatuk és biológiájuk nincs dokumentálva."
    },
    "habitat": {
      "fr": "Collines, montagnes.",
      "en": "Hills, mountains.",
      "es": "Colinas, montañas.",
      "hu": "Dombok, hegyek."
    },
    "source": "haven",
    "art": "approved",
    "image": "res://encyclopedia/creatures/smoke_hornets.webp"
  },
  {
    "id": "grey_weavers",
    "names": {
      "fr": "Tisseurs gris",
      "en": "Tisseurs gris",
      "es": "Tisseurs gris",
      "hu": "Tisseurs gris"
    },
    "description": {
      "fr": "Organismes coloniaux nommés dans les forêts de Haven, avec des colonies massives en forêt dense. Leur anatomie et leur taxonomie sont inconnues. L’image évoque leur habitat, pas une apparence établie.",
      "en": "Named colonial organisms of the forest in Haven, with massive colonies in dense forest. Their anatomy and taxonomy are unknown. The image evokes their habitat, not an established appearance.",
      "es": "Organismos coloniales del bosque en Haven, con colonias masivas en bosques densos. Se desconocen su anatomía y taxonomía. La imagen evoca su hábitat, no una apariencia confirmada.",
      "hu": "A Haven erdeiben említett telepes élőlények, sűrű erdőkben hatalmas telepekkel. Anatómiájuk és rendszertanuk ismeretlen. A kép az élőhelyet idézi, nem igazolt megjelenést."
    },
    "habitat": {
      "fr": "Forêt, forêt dense.",
      "en": "Forest, dense forest.",
      "es": "Bosque, bosque denso.",
      "hu": "Erdő, sűrű erdő."
    },
    "source": "haven",
    "art": "trace",
    "image": "res://encyclopedia/creatures/grey_weavers.webp"
  },
  {
    "id": "iron_eater",
    "names": {
      "fr": "Mange-Fer",
      "en": "Mange-Fer",
      "es": "Mange-Fer",
      "hu": "Mange-Fer"
    },
    "description": {
      "fr": "Organisme nommé dans Haven pouvant détruire du matériel métallique après une exposition prolongée. Sa taille, sa forme et sa nature biologique ne sont pas établies. L’image évoque les traces de dégradation du métal.",
      "en": "A named organism that can destroy metal equipment after prolonged exposure in Haven. Its size, shape and biological nature are not established. The image depicts traces of metal damage.",
      "es": "Organismo que puede destruir objetos metálicos tras una exposición prolongada en Haven. No se conocen tamaño, forma ni naturaleza biológica. La imagen evoca daños en el metal.",
      "hu": "A Havenben tartós kitettség után fémtárgyakat károsító élőlény. Mérete, alakja és biológiai természete nem ismert. A kép a fémen keletkezett nyomokat idézi."
    },
    "habitat": {
      "fr": "Montagnes, forêts brûlées.",
      "en": "Mountains, burnt forests.",
      "es": "Montañas, bosques quemados.",
      "hu": "Hegyek, kiégett erdők."
    },
    "source": "haven",
    "art": "trace",
    "image": "res://encyclopedia/creatures/iron_eater.webp"
  },
  {
    "id": "black_pocket",
    "names": {
      "fr": "Poche-Noire",
      "en": "Poche-Noire",
      "es": "Poche-Noire",
      "hu": "Poche-Noire"
    },
    "description": {
      "fr": "Formation organique sombre, en forme de poche ou de bulbe, récoltable dans les marais. Dans Haven, elle entre avec des insectes dans la préparation d’appâts pour rongeurs. Sa nature biologique et ses mécanismes de croissance ne sont pas établis.",
      "en": "A dark, pouch-like or bulbous organic formation harvested in marshes. In Haven it is combined with insects to prepare rodent bait. Its biological nature and growth mechanisms are not established.",
      "es": "Formación orgánica oscura, en forma de bolsa o bulbo, recolectable en pantanos. En Haven se combina con insectos para preparar cebos de roedores. No se conocen su naturaleza biológica ni sus mecanismos de crecimiento.",
      "hu": "Sötét, zsákszerű vagy hagymás szerves képződmény, amely mocsarakban gyűjthető. A Havenben rovarokkal keverve rágcsálócsali készül belőle. Biológiai természete és növekedési mechanizmusa nem ismert."
    },
    "habitat": {
      "fr": "Marais.",
      "en": "Marshes.",
      "es": "Pantanos.",
      "hu": "Mocsarak."
    },
    "source": "haven",
    "art": "working",
    "image": "res://encyclopedia/creatures/black_pocket.webp"
  },
  {
    "id": "broutemousse",
    "names": {
      "fr": "Broutemousse",
      "en": "Broutemousse",
      "es": "Broutemousse",
      "hu": "Broutemousse"
    },
    "description": {
      "fr": "Animal trapu d’apparence proche d’un rongeur, au pelage partiellement couvert de mousse d’après les représentations de Haven. On le trouve associé aux collines et aux terrains rocheux ; sa peau sert notamment à fabriquer des couvertures. Son régime alimentaire et ses habitudes restent mal connus.",
      "en": "A squat, rodent-like animal with fur partly covered in moss, according to Haven depictions. Associated with hills and rocky terrain; its hide is used for blankets. Its diet and habits remain poorly known.",
      "es": "Animal rechoncho parecido a un roedor, con pelaje parcialmente cubierto de musgo según las representaciones de Haven. Está asociado a colinas y terrenos rocosos; su piel se utiliza para fabricar mantas. Su dieta y hábitos siguen siendo poco conocidos.",
      "hu": "A Haven ábrázolásai alapján zömök, rágcsálószerű állat, részben mohával borított szőrrel. Dombokhoz és sziklás terephez kötődik; bőréből takaró készülhet. Étrendje és szokásai kevéssé ismertek."
    },
    "habitat": {
      "fr": "Collines, zones rocheuses.",
      "en": "Hills, rocky areas.",
      "es": "Colinas, zonas rocosas.",
      "hu": "Dombok, sziklás területek."
    },
    "source": "haven",
    "art": "working",
    "image": "res://encyclopedia/creatures/broutemousse.webp"
  },
  {
    "id": "dog",
    "names": {
      "fr": "Chien",
      "en": "Dog",
      "es": "Perro",
      "hu": "Kutya"
    },
    "description": {
      "fr": "Animal de l’ancien monde que les survivants croient disparu. Des traces et des souvenirs laissent entrevoir son existence, sans établir la présence d’une population vivante. L’image évoque un petit chien possible : elle ne constitue pas la preuve d’une rencontre ni d’une espèce sauvage encore répandue.",
      "en": "An animal of the old world believed extinct by survivors. Traces and memories hint at its existence, without establishing a living population. The image evokes a possible small dog; it is not proof of an encounter or of a widespread surviving wild species.",
      "es": "Animal del mundo antiguo que los supervivientes creen desaparecido. Huellas y recuerdos insinúan su existencia, sin confirmar una población viva. La imagen evoca un posible perro pequeño: no prueba un encuentro ni la existencia de una especie silvestre aún extendida.",
      "hu": "A régi világ állata, amelyet a túlélők kihaltnak hisznek. Nyomok és emlékek utalnak létezésére, de élő állományt nem igazolnak. A kép egy lehetséges kis kutyát idéz; nem bizonyít találkozást vagy elterjedt, fennmaradt vadállományt."
    },
    "habitat": {
      "fr": "Inconnu à l’époque du jeu ; présence vivante non confirmée.",
      "en": "Unknown in the game’s era; living presence unconfirmed.",
      "es": "Desconocido en la época del juego; presencia viva no confirmada.",
      "hu": "A játék korában ismeretlen; élő egyed jelenléte nem igazolt."
    },
    "source": "novels",
    "art": "evocation",
    "image": "res://encyclopedia/creatures/dog.webp"
  }
]
const BOOKS = [
  {
    "id": "soupir-1",
    "volume": 1,
    "title": "Soupir",
    "author": "Vivien René",
    "language": "en",
    "cover": "res://encyclopedia/covers/soupir-1.png",
    "source": "SOUPIR-1-EN.pdf",
    "sourceSHA256": "78c2fdb7bde7e51865a864cf3444425dc6dec8ddbc51ac998f3ee6346950cdb2",
    "chapters": [
      {
        "number": 1,
        "title": "Behind You",
        "path": "res://encyclopedia/chapters/soupir-1-01.gd",
        "pages": [
          3,
          10
        ],
        "paragraphs": 46,
        "characters": 9014
      },
      {
        "number": 2,
        "title": "The Dark",
        "path": "res://encyclopedia/chapters/soupir-1-02.gd",
        "pages": [
          11,
          21
        ],
        "paragraphs": 96,
        "characters": 10269
      },
      {
        "number": 3,
        "title": "The Night",
        "path": "res://encyclopedia/chapters/soupir-1-03.gd",
        "pages": [
          22,
          28
        ],
        "paragraphs": 39,
        "characters": 10066
      },
      {
        "number": 4,
        "title": "The Ritual",
        "path": "res://encyclopedia/chapters/soupir-1-04.gd",
        "pages": [
          29,
          44
        ],
        "paragraphs": 137,
        "characters": 18381
      },
      {
        "number": 5,
        "title": "The Expedition",
        "path": "res://encyclopedia/chapters/soupir-1-05.gd",
        "pages": [
          45,
          52
        ],
        "paragraphs": 52,
        "characters": 10047
      },
      {
        "number": 6,
        "title": "The Ronde",
        "path": "res://encyclopedia/chapters/soupir-1-06.gd",
        "pages": [
          53,
          63
        ],
        "paragraphs": 65,
        "characters": 14085
      },
      {
        "number": 7,
        "title": "The Return",
        "path": "res://encyclopedia/chapters/soupir-1-07.gd",
        "pages": [
          64,
          72
        ],
        "paragraphs": 60,
        "characters": 11148
      },
      {
        "number": 8,
        "title": "Rain and Bargaining",
        "path": "res://encyclopedia/chapters/soupir-1-08.gd",
        "pages": [
          73,
          82
        ],
        "paragraphs": 73,
        "characters": 11930
      },
      {
        "number": 9,
        "title": "The Choice",
        "path": "res://encyclopedia/chapters/soupir-1-09.gd",
        "pages": [
          83,
          90
        ],
        "paragraphs": 59,
        "characters": 9280
      },
      {
        "number": 10,
        "title": "The Gray March",
        "path": "res://encyclopedia/chapters/soupir-1-10.gd",
        "pages": [
          91,
          100
        ],
        "paragraphs": 83,
        "characters": 12119
      },
      {
        "number": 11,
        "title": "The Great Desert",
        "path": "res://encyclopedia/chapters/soupir-1-11.gd",
        "pages": [
          101,
          118
        ],
        "paragraphs": 169,
        "characters": 19929
      },
      {
        "number": 12,
        "title": "Welcome to Hell",
        "path": "res://encyclopedia/chapters/soupir-1-12.gd",
        "pages": [
          119,
          130
        ],
        "paragraphs": 106,
        "characters": 12103
      },
      {
        "number": 13,
        "title": "The Return to Verd-of-Steel",
        "path": "res://encyclopedia/chapters/soupir-1-13.gd",
        "pages": [
          131,
          138
        ],
        "paragraphs": 57,
        "characters": 9988
      },
      {
        "number": 14,
        "title": "Coda",
        "path": "res://encyclopedia/chapters/soupir-1-14.gd",
        "pages": [
          139,
          152
        ],
        "paragraphs": 119,
        "characters": 14867
      }
    ],
    "summary": {
      "en": "In Verd-Steel, Jure grows up surrounded by hunger, ash and the unending Drone.",
      "fr": "À Verd-Steel, Jure grandit parmi la faim, les cendres et le Bourdon incessant.",
      "es": "En Verd-Steel, Jure crece entre el hambre, la ceniza y el incesante Zumbido.",
      "hu": "Verd-Steelben Jure az éhség, a hamu és a szüntelen Zúgás világában nő fel."
    }
  },
  {
    "id": "soupir-2",
    "volume": 2,
    "title": "Soupir II",
    "author": "Vivien René",
    "language": "en",
    "cover": "res://encyclopedia/covers/soupir-2.png",
    "source": "SOUPIR-2-EN.pdf",
    "sourceSHA256": "8c3cdd55cb0871cf3de2a638899070588f580be0e3080f64f92523ac6c374cbe",
    "chapters": [
      {
        "number": 1,
        "title": "The Convoy",
        "path": "res://encyclopedia/chapters/soupir-2-01.gd",
        "pages": [
          3,
          12
        ],
        "paragraphs": 85,
        "characters": 10620
      },
      {
        "number": 2,
        "title": "Getting Back Up",
        "path": "res://encyclopedia/chapters/soupir-2-02.gd",
        "pages": [
          13,
          27
        ],
        "paragraphs": 131,
        "characters": 17125
      },
      {
        "number": 3,
        "title": "The Warm Corpse",
        "path": "res://encyclopedia/chapters/soupir-2-03.gd",
        "pages": [
          28,
          38
        ],
        "paragraphs": 97,
        "characters": 12146
      },
      {
        "number": 4,
        "title": "The City",
        "path": "res://encyclopedia/chapters/soupir-2-04.gd",
        "pages": [
          39,
          54
        ],
        "paragraphs": 120,
        "characters": 20187
      },
      {
        "number": 5,
        "title": "The Blob of Delirium",
        "path": "res://encyclopedia/chapters/soupir-2-05.gd",
        "pages": [
          55,
          68
        ],
        "paragraphs": 147,
        "characters": 13801
      },
      {
        "number": 6,
        "title": "The Rescue",
        "path": "res://encyclopedia/chapters/soupir-2-06.gd",
        "pages": [
          69,
          75
        ],
        "paragraphs": 60,
        "characters": 7660
      },
      {
        "number": 7,
        "title": "The War of the Rondes",
        "path": "res://encyclopedia/chapters/soupir-2-07.gd",
        "pages": [
          76,
          92
        ],
        "paragraphs": 147,
        "characters": 19879
      },
      {
        "number": 8,
        "title": "The Field of Rondes",
        "path": "res://encyclopedia/chapters/soupir-2-08.gd",
        "pages": [
          93,
          118
        ],
        "paragraphs": 255,
        "characters": 29357
      },
      {
        "number": 9,
        "title": "The Circle",
        "path": "res://encyclopedia/chapters/soupir-2-09.gd",
        "pages": [
          119,
          126
        ],
        "paragraphs": 76,
        "characters": 8026
      },
      {
        "number": 10,
        "title": "What Isn’t Right",
        "path": "res://encyclopedia/chapters/soupir-2-10.gd",
        "pages": [
          127,
          145
        ],
        "paragraphs": 133,
        "characters": 22506
      },
      {
        "number": 11,
        "title": "Ayla, Final Note",
        "path": "res://encyclopedia/chapters/soupir-2-11.gd",
        "pages": [
          146,
          165
        ],
        "paragraphs": 213,
        "characters": 20696
      },
      {
        "number": 12,
        "title": "The Field of the Dead",
        "path": "res://encyclopedia/chapters/soupir-2-12.gd",
        "pages": [
          166,
          176
        ],
        "paragraphs": 84,
        "characters": 12158
      },
      {
        "number": 13,
        "title": "The Retreat",
        "path": "res://encyclopedia/chapters/soupir-2-13.gd",
        "pages": [
          177,
          187
        ],
        "paragraphs": 98,
        "characters": 11792
      },
      {
        "number": 14,
        "title": "The Storm",
        "path": "res://encyclopedia/chapters/soupir-2-14.gd",
        "pages": [
          188,
          198
        ],
        "paragraphs": 117,
        "characters": 10084
      },
      {
        "number": 15,
        "title": "The Ridge",
        "path": "res://encyclopedia/chapters/soupir-2-15.gd",
        "pages": [
          199,
          206
        ],
        "paragraphs": 78,
        "characters": 7979
      }
    ],
    "summary": {
      "en": "After a convoy disaster, Ilan must cross a world where the earth itself can kill.",
      "fr": "Après la catastrophe d'un convoi, Ilan traverse un monde où la terre elle-même est mortelle.",
      "es": "Tras la catástrofe de un convoy, Ilan debe atravesar un mundo donde la propia tierra puede matar.",
      "hu": "Egy konvoj pusztulása után Ilannak át kell kelnie egy világon, ahol maga a föld is ölhet."
    }
  },
  {
    "id": "soupir-3",
    "volume": 3,
    "title": "Soupir III",
    "author": "Vivien René",
    "language": "en",
    "cover": "res://encyclopedia/covers/soupir-3.png",
    "source": "SOUPIR-3-EN.pdf",
    "sourceSHA256": "fda16f0420b74fcdf1a0225b6367a1a92ece7c37091534008bddf972679005c9",
    "chapters": [
      {
        "number": 1,
        "title": "The Garden",
        "path": "res://encyclopedia/chapters/soupir-3-01.gd",
        "pages": [
          3,
          24
        ],
        "paragraphs": 228,
        "characters": 22877
      },
      {
        "number": 2,
        "title": "The Trap",
        "path": "res://encyclopedia/chapters/soupir-3-02.gd",
        "pages": [
          25,
          52
        ],
        "paragraphs": 309,
        "characters": 26800
      },
      {
        "number": 3,
        "title": "The Thief",
        "path": "res://encyclopedia/chapters/soupir-3-03.gd",
        "pages": [
          53,
          66
        ],
        "paragraphs": 149,
        "characters": 13675
      },
      {
        "number": 4,
        "title": "Happiness",
        "path": "res://encyclopedia/chapters/soupir-3-04.gd",
        "pages": [
          67,
          91
        ],
        "paragraphs": 255,
        "characters": 24144
      },
      {
        "number": 5,
        "title": "The Contamination",
        "path": "res://encyclopedia/chapters/soupir-3-05.gd",
        "pages": [
          92,
          130
        ],
        "paragraphs": 408,
        "characters": 39657
      },
      {
        "number": 6,
        "title": "Abandonment",
        "path": "res://encyclopedia/chapters/soupir-3-06.gd",
        "pages": [
          131,
          158
        ],
        "paragraphs": 265,
        "characters": 30470
      },
      {
        "number": 7,
        "title": "The March",
        "path": "res://encyclopedia/chapters/soupir-3-07.gd",
        "pages": [
          159,
          177
        ],
        "paragraphs": 220,
        "characters": 16554
      },
      {
        "number": 8,
        "title": "The Ashen Ones",
        "path": "res://encyclopedia/chapters/soupir-3-08.gd",
        "pages": [
          178,
          192
        ],
        "paragraphs": 122,
        "characters": 17302
      },
      {
        "number": 9,
        "title": "Hunger",
        "path": "res://encyclopedia/chapters/soupir-3-09.gd",
        "pages": [
          193,
          221
        ],
        "paragraphs": 288,
        "characters": 29710
      },
      {
        "number": 10,
        "title": "The Glassmakers",
        "path": "res://encyclopedia/chapters/soupir-3-10.gd",
        "pages": [
          222,
          239
        ],
        "paragraphs": 170,
        "characters": 18066
      },
      {
        "number": 11,
        "title": "The Purifying Fire",
        "path": "res://encyclopedia/chapters/soupir-3-11.gd",
        "pages": [
          240,
          271
        ],
        "paragraphs": 362,
        "characters": 28833
      },
      {
        "number": 12,
        "title": "The Climb",
        "path": "res://encyclopedia/chapters/soupir-3-12.gd",
        "pages": [
          272,
          285
        ],
        "paragraphs": 90,
        "characters": 17397
      },
      {
        "number": 13,
        "title": "The Cairn",
        "path": "res://encyclopedia/chapters/soupir-3-13.gd",
        "pages": [
          286,
          295
        ],
        "paragraphs": 56,
        "characters": 13777
      },
      {
        "number": 14,
        "title": "The Decision",
        "path": "res://encyclopedia/chapters/soupir-3-14.gd",
        "pages": [
          296,
          302
        ],
        "paragraphs": 47,
        "characters": 8742
      },
      {
        "number": 15,
        "title": "The Cave",
        "path": "res://encyclopedia/chapters/soupir-3-15.gd",
        "pages": [
          303,
          315
        ],
        "paragraphs": 94,
        "characters": 15063
      }
    ],
    "summary": {
      "en": "A family shelters in a secluded mountain garden while danger waits beyond its cliffs.",
      "fr": "Une famille vit à l'abri dans un jardin de montagne, tandis que le danger attend au-delà des falaises.",
      "es": "Una familia se refugia en un jardín de montaña mientras el peligro acecha más allá de los acantilados.",
      "hu": "Egy család eldugott hegyi kertben talál menedéket, a sziklákon túl azonban veszély leselkedik."
    }
  }
]
const BOOK_COPY = {
  "en": {
    "menu": "Library",
    "title": "The novels of SOUPIR",
    "intro": "Read the three complete novels that inspired The Bastion, free and offline.",
    "note": "English editions. These books may reveal creatures, locations and events you have not yet encountered in the game.",
    "chapters": "Chapters",
    "read": "Read",
    "continue": "Continue reading",
    "close": "Close library",
    "returnBooks": "All books",
    "contents": "Contents",
    "previous": "Previous",
    "next": "Next",
    "small": "Smaller type",
    "big": "Larger type",
    "progress": "Resume at chapter {chapter}",
    "loading": "Opening chapter…",
    "error": "This chapter could not be loaded. Check the books folder in the game assets.",
    "retry": "Try again",
    "english": "Full novel · English",
    "noProgress": "Start reading",
    "chapter": "Chapter {number}",
    "position": "Reading position saved locally"
  },
  "fr": {
    "menu": "Bibliothèque",
    "title": "Les romans de SOUPIR",
    "intro": "Retrouvez gratuitement et hors connexion les trois romans à l'origine du Bastion.",
    "note": "Éditions anglaises. Ces livres peuvent révéler des créatures, lieux et événements encore inconnus dans le jeu.",
    "chapters": "Chapitres",
    "read": "Lire",
    "continue": "Reprendre la lecture",
    "close": "Fermer la bibliothèque",
    "returnBooks": "Tous les livres",
    "contents": "Sommaire",
    "previous": "Précédent",
    "next": "Suivant",
    "small": "Réduire le texte",
    "big": "Agrandir le texte",
    "progress": "Reprendre au chapitre {chapter}",
    "loading": "Ouverture du chapitre…",
    "error": "Ce chapitre n'a pas pu être chargé. Vérifiez le dossier des livres dans les ressources du jeu.",
    "retry": "Réessayer",
    "english": "Roman intégral · Anglais",
    "noProgress": "Commencer la lecture",
    "chapter": "Chapitre {number}",
    "position": "Progression mémorisée sur cet appareil"
  },
  "es": {
    "menu": "Biblioteca",
    "title": "Las novelas de SOUPIR",
    "intro": "Lee gratuitamente y sin conexión las tres novelas que inspiraron The Bastion.",
    "note": "Ediciones en inglés. Los libros pueden revelar criaturas, lugares y acontecimientos que aún no conoces en el juego.",
    "chapters": "Capítulos",
    "read": "Leer",
    "continue": "Continuar leyendo",
    "close": "Cerrar biblioteca",
    "returnBooks": "Todos los libros",
    "contents": "Índice",
    "previous": "Anterior",
    "next": "Siguiente",
    "small": "Texto más pequeño",
    "big": "Texto más grande",
    "progress": "Retomar en el capítulo {chapter}",
    "loading": "Abriendo capítulo…",
    "error": "No se pudo cargar el capítulo. Comprueba los archivos de los libros en los recursos del juego.",
    "retry": "Reintentar",
    "english": "Novela completa · Inglés",
    "noProgress": "Empezar a leer",
    "chapter": "Capítulo {number}",
    "position": "Progreso guardado en este dispositivo"
  },
  "hu": {
    "menu": "Könyvtár",
    "title": "A SOUPIR regényei",
    "intro": "Olvasd el ingyen és offline a The Bastion világát ihlető három teljes regényt.",
    "note": "Angol nyelvű kiadások. A könyvek a játékban még ismeretlen lényeket, helyeket és eseményeket fedhetnek fel.",
    "chapters": "Fejezetek",
    "read": "Olvasás",
    "continue": "Olvasás folytatása",
    "close": "Könyvtár bezárása",
    "returnBooks": "Összes könyv",
    "contents": "Tartalomjegyzék",
    "previous": "Előző",
    "next": "Következő",
    "small": "Kisebb betűk",
    "big": "Nagyobb betűk",
    "progress": "Folytatás a(z) {chapter}. fejezettől",
    "loading": "Fejezet megnyitása…",
    "error": "A fejezet nem tölthető be. Ellenőrizd a játék könyvfájljait.",
    "retry": "Újrapróbálás",
    "english": "Teljes regény · Angol",
    "noProgress": "Olvasás kezdése",
    "chapter": "{number}. fejezet",
    "position": "Az olvasási helyzetet a készülék menti"
  }
}
const UI = {
  "fr": {
    "Bestiaire": "Bestiaire",
    "Romans": "Romans",
    "Les formes de vie de SOUPIR": "Les formes de vie de SOUPIR",
    "Habitat": "Habitat",
    "Romans SOUPIR": "Romans SOUPIR",
    "The Bastion et Haven": "The Bastion et Haven",
    "Haven · référence du jeu": "Haven · référence du jeu",
    "Illustration originale de Haven": "Illustration originale de Haven",
    "Illustration de lieu originale du Bastion": "Illustration de lieu originale du Bastion",
    "Illustration conceptuelle à valider": "Illustration conceptuelle à valider",
    "Évocation des traces ou de l’habitat · apparence inconnue": "Évocation des traces ou de l’habitat · apparence inconnue",
    "Les fiches distinguent les romans, les jeux et les illustrations provisoires. Certaines formes de vie sont des ressources plutôt que des animaux.": "Formes de vie, ressources et phénomènes du réseau de SOUPIR. Les illustrations retenues ne fixent pas une anatomie inconnue ; certaines fiches restent hypothétiques.",
    "Retour à l’encyclopédie": "Retour à l’encyclopédie",
    "Agrandir": "Agrandir",
    "Encyclopédie de SOUPIR": "Encyclopédie de SOUPIR",
    "Consulter les objets, professions, compétences, institutions, formes de vie et les trois romans.": "Consulter les objets, professions, compétences, institutions, formes de vie et les trois romans.",
    "Illustration retenue": "Illustration retenue",
    "Illustration retenue provisoirement · style à affiner": "Illustration retenue provisoirement · style à affiner",
    "Évocation · présence vivante non confirmée": "Évocation · présence vivante non confirmée"
  },
  "en": {
    "Bestiaire": "Bestiary",
    "Romans": "Novels",
    "Les formes de vie de SOUPIR": "The life forms of SOUPIR",
    "Habitat": "Habitat",
    "Romans SOUPIR": "SOUPIR novels",
    "The Bastion et Haven": "The Bastion and Haven",
    "Haven · référence du jeu": "Haven · game reference",
    "Illustration originale de Haven": "Original Haven illustration",
    "Illustration de lieu originale du Bastion": "Original Bastion location illustration",
    "Illustration conceptuelle à valider": "Concept illustration pending approval",
    "Évocation des traces ou de l’habitat · apparence inconnue": "Habitat or traces · appearance unknown",
    "Les fiches distinguent les romans, les jeux et les illustrations provisoires. Certaines formes de vie sont des ressources plutôt que des animaux.": "SOUPIR life forms, resources and network phenomena. Selected illustrations do not establish unknown anatomy; some entries remain hypothetical.",
    "Retour à l’encyclopédie": "Back to encyclopedia",
    "Agrandir": "Enlarge",
    "Encyclopédie de SOUPIR": "SOUPIR encyclopedia",
    "Consulter les objets, professions, compétences, institutions, formes de vie et les trois romans.": "Browse items, professions, skills, institutions, life forms and the three novels.",
    "Illustration retenue": "Selected illustration",
    "Illustration retenue provisoirement · style à affiner": "Provisionally selected illustration · style to refine",
    "Évocation · présence vivante non confirmée": "Evocative illustration · living presence unconfirmed"
  },
  "es": {
    "Bestiaire": "Bestiario",
    "Romans": "Novelas",
    "Les formes de vie de SOUPIR": "Las formas de vida de SOUPIR",
    "Habitat": "Hábitat",
    "Romans SOUPIR": "Novelas SOUPIR",
    "The Bastion et Haven": "The Bastion y Haven",
    "Haven · référence du jeu": "Haven · referencia del juego",
    "Illustration originale de Haven": "Ilustración original de Haven",
    "Illustration de lieu originale du Bastion": "Ilustración original de un lugar de The Bastion",
    "Illustration conceptuelle à valider": "Ilustración conceptual pendiente de aprobación",
    "Évocation des traces ou de l’habitat · apparence inconnue": "Hábitat o rastros · aspecto desconocido",
    "Les fiches distinguent les romans, les jeux et les illustrations provisoires. Certaines formes de vie sont des ressources plutôt que des animaux.": "Formas de vida, recursos y fenómenos de la red de SOUPIR. Las ilustraciones seleccionadas no establecen una anatomía desconocida; algunas fichas siguen siendo hipotéticas.",
    "Retour à l’encyclopédie": "Volver a la enciclopedia",
    "Agrandir": "Ampliar",
    "Encyclopédie de SOUPIR": "Enciclopedia de SOUPIR",
    "Consulter les objets, professions, compétences, institutions, formes de vie et les trois romans.": "Consulta objetos, profesiones, habilidades, instituciones, formas de vida y las tres novelas.",
    "Illustration retenue": "Ilustración seleccionada",
    "Illustration retenue provisoirement · style à affiner": "Ilustración seleccionada provisionalmente · estilo por afinar",
    "Évocation · présence vivante non confirmée": "Evocación · presencia viva no confirmada"
  },
  "hu": {
    "Bestiaire": "Bestiárium",
    "Romans": "Regények",
    "Les formes de vie de SOUPIR": "A SOUPIR életformái",
    "Habitat": "Élőhely",
    "Romans SOUPIR": "SOUPIR-regények",
    "The Bastion et Haven": "The Bastion és Haven",
    "Haven · référence du jeu": "Haven · játékreferencia",
    "Illustration originale de Haven": "Eredeti Haven-illusztráció",
    "Illustration de lieu originale du Bastion": "Eredeti Bastion-helyszínillusztráció",
    "Illustration conceptuelle à valider": "Jóváhagyásra váró koncepcióillusztráció",
    "Évocation des traces ou de l’habitat · apparence inconnue": "Élőhely vagy nyomok · ismeretlen megjelenés",
    "Les fiches distinguent les romans, les jeux et les illustrations provisoires. Certaines formes de vie sont des ressources plutôt que des animaux.": "A SOUPIR életformái, erőforrásai és hálózati jelenségei. A kiválasztott illusztrációk nem rögzítik az ismeretlen anatómiát; egyes bejegyzések feltételezéseken alapulnak.",
    "Retour à l’encyclopédie": "Vissza az enciklopédiához",
    "Agrandir": "Nagyítás",
    "Encyclopédie de SOUPIR": "SOUPIR-enciklopédia",
    "Consulter les objets, professions, compétences, institutions, formes de vie et les trois romans.": "Tárgyak, szakmák, képességek, intézmények, életformák és a három regény.",
    "Illustration retenue": "Kiválasztott illusztráció",
    "Illustration retenue provisoirement · style à affiner": "Ideiglenesen kiválasztott illusztráció · a stílus finomítandó",
    "Évocation · présence vivante non confirmée": "Hangulati ábrázolás · élő egyed jelenléte nem igazolt"
  }
}

static func local(value: Dictionary, language: String) -> String:
    return Locale.localized(value,language)

static func book_copy(key: String, language: String) -> String:
    return str(BOOK_COPY.get(language, BOOK_COPY["en"]).get(key, key))

static func book(id: String) -> Dictionary:
    for entry in BOOKS:
        if str(entry["id"]) == id:
            return entry
    return {}

static func creature(id: String) -> Dictionary:
    for entry in CREATURES:
        if str(entry["id"]) == id:
            return entry
    return {}
