--!strict

export type FruitRarity = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic"

export type AbilityKind = "Damage" | "Control" | "Mobility" | "Defense" | "Utility"

export type FruitAbility = {
  id: string,
  name: string,
  kind: AbilityKind,
  cooldown: number,
  description: string,
}

export type Fruit = {
  id: string,
  name: string,
  rarity: FruitRarity,
  v01: boolean,
  abilities: { FruitAbility },
  drawback: string,
}

local Fruits: { Fruit } = {
  {
    id = "HollowTide",
    name = "Marea Hueca",
    rarity = "Common",
    v01 = true,
    abilities = {
      {
        id = "HollowTide_Reflux",
        name = "Reflujo",
        kind = "Control",
        cooldown = 7,
        description = "Atrae a los enemigos cercanos hacia un punto y los frena un instante.",
      },
      {
        id = "HollowTide_MuffledTide",
        name = "Marea Sorda",
        kind = "Control",
        cooldown = 11,
        description = "Extiende una marea baja que ralentiza a quien pisa la zona.",
      },
      {
        id = "HollowTide_FoamStep",
        name = "Paso de Espuma",
        kind = "Mobility",
        cooldown = 9,
        description = "Deslizamiento corto sobre una capa de espuma; cruza agua poco profunda.",
      },
    },
    drawback = "Lejos del agua pierde un 30% de alcance y daño; sus controles son breves.",
  },
  {
    id = "WanderingEmber",
    name = "Brasa Errante",
    rarity = "Common",
    v01 = true,
    abilities = {
      {
        id = "WanderingEmber_Spark",
        name = "Chispa Viajera",
        kind = "Damage",
        cooldown = 5,
        description = "Proyectil de brasa que prende al primer objetivo que golpea.",
      },
      {
        id = "WanderingEmber_EmberRing",
        name = "Círculo de Ascuas",
        kind = "Control",
        cooldown = 10,
        description = "Anillo de ascuas que bloquea el paso y quema a quien lo cruza.",
      },
      {
        id = "WanderingEmber_Flight",
        name = "Pirovuelo",
        kind = "Mobility",
        cooldown = 12,
        description = "Impulso corto que deja un rastro de chispas en el suelo.",
      },
    },
    drawback = "El agua apaga sus brasas: al mojarse, las habilidades entran en cooldown extra y Pirovuelo no funciona.",
  },
  {
    id = "AcidSalt",
    name = "Salitre Ácido",
    rarity = "Common",
    v01 = false,
    abilities = {
      {
        id = "AcidSalt_Brine",
        name = "Salmuera",
        kind = "Damage",
        cooldown = 6,
        description = "Chorro salino que corroe la armadura y reduce la defensa del objetivo.",
      },
      {
        id = "AcidSalt_Crust",
        name = "Costra",
        kind = "Defense",
        cooldown = 13,
        description = "Cristales de sal endurecen la piel y reflejan parte del daño recibido.",
      },
      {
        id = "AcidSalt_SaltFog",
        name = "Niebla Salina",
        kind = "Utility",
        cooldown = 15,
        description = "Nube de sal que oculta a los aliados y marca a los enemigos que la atraviesan.",
      },
    },
    drawback = "Deshidrata al usuario: sin agua cercana pierde regeneración y acumula daño lento si abusa de sus habilidades.",
  },
  {
    id = "StoneCoral",
    name = "Coral Pétreo",
    rarity = "Uncommon",
    v01 = true,
    abilities = {
      {
        id = "StoneCoral_Wall",
        name = "Muro de Coral",
        kind = "Defense",
        cooldown = 14,
        description = "Levanta un muro de coral que absorbe proyectiles y bloquea pasos estrechos.",
      },
      {
        id = "StoneCoral_Lance",
        name = "Lanza Calcárea",
        kind = "Damage",
        cooldown = 8,
        description = "Estocada de coral que empuja y perfora parte de la defensa.",
      },
      {
        id = "StoneCoral_Shell",
        name = "Caparazón",
        kind = "Defense",
        cooldown = 18,
        description = "Cierra un caparazón pétreo que reduce el daño recibido durante unos segundos.",
      },
    },
    drawback = "Peso extremo: -20% de velocidad, no puede nadar y el fuego le hace daño extra.",
  },
  {
    id = "WovenMist",
    name = "Bruma Tejida",
    rarity = "Uncommon",
    v01 = false,
    abilities = {
      {
        id = "WovenMist_Veil",
        name = "Velo de Bruma",
        kind = "Utility",
        cooldown = 9,
        description = "Envuelve al usuario en bruma y difumina su silueta ante los enemigos.",
      },
      {
        id = "WovenMist_FalseDouble",
        name = "Doble Falso",
        kind = "Utility",
        cooldown = 16,
        description = "Crea una copia de bruma que atrae ataques durante unos segundos.",
      },
      {
        id = "WovenMist_Whisper",
        name = "Susurro",
        kind = "Control",
        cooldown = 12,
        description = "Susurro que confunde y reduce la precisión de los enemigos cercanos.",
      },
    },
    drawback = "Daño directo muy bajo; el viento y las habilidades de área disipan la bruma al instante.",
  },
  {
    id = "BrokenEcho",
    name = "Eco Roto",
    rarity = "Uncommon",
    v01 = false,
    abilities = {
      {
        id = "BrokenEcho_DullPulse",
        name = "Pulso Sordo",
        kind = "Damage",
        cooldown = 7,
        description = "Onda de presión que daña y empuja en cono.",
      },
      {
        id = "BrokenEcho_ShatteredCry",
        name = "Grito Quebrado",
        kind = "Control",
        cooldown = 13,
        description = "Grito agudo que aturde brevemente a los enemigos cercanos.",
      },
      {
        id = "BrokenEcho_AbsoluteEar",
        name = "Oído Absoluto",
        kind = "Utility",
        cooldown = 10,
        description = "Revela enemigos ocultos y trampas en un radio amplio.",
      },
    },
    drawback = "El ruido la delata: revela su posición y recibe daño extra de ataques sónicos.",
  },
  {
    id = "Gale",
    name = "Vendaval",
    rarity = "Rare",
    v01 = false,
    abilities = {
      {
        id = "Gale_Gust",
        name = "Ráfaga",
        kind = "Damage",
        cooldown = 6,
        description = "Ráfaga cortante que empuja y daña en línea.",
      },
      {
        id = "Gale_Vortex",
        name = "Torbellino",
        kind = "Control",
        cooldown = 14,
        description = "Torbellino que levanta enemigos y los deja expuestos unos instantes.",
      },
      {
        id = "Gale_Glide",
        name = "Planeo",
        kind = "Mobility",
        cooldown = 11,
        description = "Corriente ascendente que permite planear y reposicionarse.",
      },
    },
    drawback = "En interiores o sin espacio aéreo pierde potencia; su defensa es la más baja del catálogo.",
  },
  {
    id = "ColdAsh",
    name = "Ceniza Fría",
    rarity = "Rare",
    v01 = false,
    abilities = {
      {
        id = "ColdAsh_AshCloud",
        name = "Nube de Ceniza",
        kind = "Control",
        cooldown = 12,
        description = "Nube densa que reduce visión y velocidad dentro de la zona.",
      },
      {
        id = "ColdAsh_WitherConstruct",
        name = "Constructo Yermo",
        kind = "Defense",
        cooldown = 20,
        description = "Levanta un siervo de ceniza que bloquea ataques y golpea a los cercanos.",
      },
      {
        id = "ColdAsh_GreyBreath",
        name = "Aliento Gris",
        kind = "Damage",
        cooldown = 9,
        description = "Exhala ceniza que quema lentamente y reduce la curación recibida por el objetivo.",
      },
    },
    drawback = "No puede recibir curación mágica; sus constructos se deshacen al mojarse.",
  },
  {
    id = "BlindingGlare",
    name = "Fulgor Ciego",
    rarity = "Epic",
    v01 = false,
    abilities = {
      {
        id = "BlindingGlare_Flash",
        name = "Destello",
        kind = "Control",
        cooldown = 10,
        description = "Destello repentino que ciega a quien lo mira de frente.",
      },
      {
        id = "BlindingGlare_SolarLance",
        name = "Lanza Solar",
        kind = "Damage",
        cooldown = 8,
        description = "Lanza de luz concentrada que atraviesa a varios objetivos en línea.",
      },
      {
        id = "BlindingGlare_Mirage",
        name = "Espejismo",
        kind = "Utility",
        cooldown = 17,
        description = "Espejismo luminoso que confunde y redirige parte de los ataques.",
      },
    },
    drawback = "En oscuridad total pierde potencia; Destello la deslumbra si lo usa a corta distancia.",
  },
  {
    id = "WoundedChimera",
    name = "Quimera Herida",
    rarity = "Epic",
    v01 = false,
    abilities = {
      {
        id = "WoundedChimera_BorrowedClaw",
        name = "Garra Prestada",
        kind = "Damage",
        cooldown = 7,
        description = "Garra mutada que desgarra y aplica sangrado.",
      },
      {
        id = "WoundedChimera_BeastHide",
        name = "Piel de Bestia",
        kind = "Defense",
        cooldown = 15,
        description = "Piel gruesa que absorbe daño y resiste empujes.",
      },
      {
        id = "WoundedChimera_AberrantLeap",
        name = "Salto Aberrante",
        kind = "Mobility",
        cooldown = 12,
        description = "Salto deforme que cruza obstáculos y aplasta al caer.",
      },
    },
    drawback = "Cada uso muta una extremidad al azar y aplica una penalización temporal a velocidad, precisión o defensa.",
  },
  {
    id = "BuriedTundra",
    name = "Tundra Sepulta",
    rarity = "Legendary",
    v01 = false,
    abilities = {
      {
        id = "BuriedTundra_Permafrost",
        name = "Permafrost",
        kind = "Control",
        cooldown = 16,
        description = "Congela el suelo y atrapa a los enemigos dentro de la zona.",
      },
      {
        id = "BuriedTundra_IceLance",
        name = "Lanza de Hielo",
        kind = "Damage",
        cooldown = 10,
        description = "Proyectil de hielo que perfora y ralentiza al objetivo.",
      },
      {
        id = "BuriedTundra_GlacialTomb",
        name = "Sepultura Glacial",
        kind = "Control",
        cooldown = 35,
        description = "Sella a un enemigo en un bloque de hielo; se rompe con daño concentrado.",
      },
    },
    drawback = "El calor derrite sus defensas; en islas volcánicas sus cooldowns aumentan un 25%.",
  },
  {
    id = "Abyss",
    name = "Abismo",
    rarity = "Mythic",
    v01 = false,
    abilities = {
      {
        id = "Abyss_SunkenGravity",
        name = "Gravedad Hundida",
        kind = "Control",
        cooldown = 20,
        description = "Aplasta una zona con gravedad aumentada y frena a los enemigos atrapados.",
      },
      {
        id = "Abyss_VoidBite",
        name = "Mordida del Vacío",
        kind = "Damage",
        cooldown = 14,
        description = "Mordisco de vacío que ignora parte de la defensa del objetivo.",
      },
      {
        id = "Abyss_ThresholdStep",
        name = "Paso Umbral",
        kind = "Mobility",
        cooldown = 18,
        description = "Salto instantáneo a un punto cercano a través del vacío.",
      },
    },
    drawback = "Cada habilidad consume vida además de energía; cooldowns largos y la curación recibida se reduce un 50% durante 3 s.",
  },
}

for _, fruit in Fruits do
  table.freeze(fruit.abilities)
  table.freeze(fruit)
end

return table.freeze(Fruits)
