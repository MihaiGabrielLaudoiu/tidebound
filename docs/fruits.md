# Catálogo de frutas — Abyss Fruits

Fuente de verdad: `src/shared/Fruits/init.luau`. Son 12 frutas originales, cada una con rareza,
3 habilidades y una contrapartida. Exactamente 3 están marcadas para v0.1 (`v01 = true`).

## Reglas del catálogo

- **Nombres originales**: ninguno procede de una franquicia existente.
- **Rareza orientativa**: indica rareza de obtención y presupuesto de potencia, no una jerarquía
  de "mejor a peor". Una fruta Common bien usada debe poder ganar a una Mythic.
- **Tres habilidades**: una de daño/control, una de movilidad/defensa y una utilitaria o de control
  de zona. Todas tienen cooldown en segundos; el servidor los valida.
- **Contrapartida obligatoria**: ninguna fruta es puramente ofensiva ni puramente defensiva. La
  contrapartida se aplica en servidor y debe ser visible para el jugador.
- **Sin pay-to-win**: la rareza no cambia el techo de habilidad, solo la frecuencia de obtención.

## Distribución

| Rareza    | Frutas | Total |
| --------- | ------ | ----- |
| Common    | Marea Hueca, Brasa Errante, Salitre Ácido | 3 |
| Uncommon  | Coral Pétreo, Bruma Tejida, Eco Roto | 3 |
| Rare      | Vendaval, Ceniza Fría | 2 |
| Epic      | Fulgor Ciego, Quimera Herida | 2 |
| Legendary | Tundra Sepulta | 1 |
| Mythic    | Abismo | 1 |

## Frutas de v0.1

Las tres primeras cubren los tres roles básicos para poder probar el bucle completo sin depender
de contenido de rareza alta:

1. **Marea Hueca** — control de zona y reposicionamiento. Barata de entender, enseña el valor de
   pelear cerca del agua.
2. **Brasa Errante** — daño y presión de área. Es la fruta de referencia para medir el DPS base.
3. **Coral Pétreo** — tanque y negación de espacio. Sirve para probar bosses y duelos con una
   defensa clara y contrapartida evidente.

## Tabla de datos

| Fruta | id | Rareza | v0.1 | Habilidades (cooldown) | Contrapartida |
| ----- | -- | ------ | ---- | ---------------------- | ------------- |
| Marea Hueca | `HollowTide` | Common | Sí | Reflujo (7 s), Marea Sorda (11 s), Paso de Espuma (9 s) | Lejos del agua pierde un 30% de alcance y daño; sus controles son breves. |
| Brasa Errante | `WanderingEmber` | Common | Sí | Chispa Viajera (5 s), Círculo de Ascuas (10 s), Pirovuelo (12 s) | El agua apaga sus brasas: al mojarse, las habilidades entran en cooldown extra y Pirovuelo no funciona. |
| Salitre Ácido | `AcidSalt` | Common | No | Salmuera (6 s), Costra (13 s), Niebla Salina (15 s) | Deshidrata al usuario: sin agua cercana pierde regeneración y acumula daño lento si abusa de sus habilidades. |
| Coral Pétreo | `StoneCoral` | Uncommon | Sí | Muro de Coral (14 s), Lanza Calcárea (8 s), Caparazón (18 s) | Peso extremo: -20% de velocidad, no puede nadar y el fuego le hace daño extra. |
| Bruma Tejida | `WovenMist` | Uncommon | No | Velo de Bruma (9 s), Doble Falso (16 s), Susurro (12 s) | Daño directo muy bajo; el viento y las habilidades de área disipan la bruma al instante. |
| Eco Roto | `BrokenEcho` | Uncommon | No | Pulso Sordo (7 s), Grito Quebrado (13 s), Oído Absoluto (10 s) | El ruido la delata: revela su posición y recibe daño extra de ataques sónicos. |
| Vendaval | `Gale` | Rare | No | Ráfaga (6 s), Torbellino (14 s), Planeo (11 s) | En interiores o sin espacio aéreo pierde potencia; su defensa es la más baja del catálogo. |
| Ceniza Fría | `ColdAsh` | Rare | No | Nube de Ceniza (12 s), Constructo Yermo (20 s), Aliento Gris (9 s) | No puede recibir curación mágica; sus constructos se deshacen al mojarse. |
| Fulgor Ciego | `BlindingGlare` | Epic | No | Destello (10 s), Lanza Solar (8 s), Espejismo (17 s) | En oscuridad total pierde potencia; Destello la deslumbra si lo usa a corta distancia. |
| Quimera Herida | `WoundedChimera` | Epic | No | Garra Prestada (7 s), Piel de Bestia (15 s), Salto Aberrante (12 s) | Cada uso muta una extremidad al azar y aplica una penalización temporal a velocidad, precisión o defensa. |
| Tundra Sepulta | `BuriedTundra` | Legendary | No | Permafrost (16 s), Lanza de Hielo (10 s), Sepultura Glacial (35 s) | El calor derrite sus defensas; en islas volcánicas sus cooldowns aumentan un 25%. |
| Abismo | `Abyss` | Mythic | No | Gravedad Hundida (20 s), Mordida del Vacío (14 s), Paso Umbral (18 s) | Cada habilidad consume vida además de energía; cooldowns largos y la curación recibida se reduce un 50% durante 3 s. |

## Balance por fruta

### Marea Hueca (Common, v0.1)

Control barato y fiable. Reflujo separa equipos y Marea Sorda castiga zonas cerradas, pero el
daño es bajo y depende de pelear cerca de agua. Es la fruta de introducción al control de espacio;
su techo sube en islas con costa y baja en interiores secos.

### Brasa Errante (Common, v0.1)

Daño constante con Chispa Viajera y presión de zona con Círculo de Ascuas. Pirovuelo le da una
salida, pero el agua la castiga con cooldowns extra. Debe ganar por desgaste y castigar agrupaciones,
no por ráfagas instantáneas.

### Salitre Ácido (Common, no v0.1)

Corroe defensas y aporta utilidad con Niebla Salina, pero su contrapartida la obliga a pelear cerca
de agua o a aceptar daño lento. Es una fruta de soporte agresivo: buena en equipo, mediocre en
supervivencia individual.

### Coral Pétreo (Uncommon, v0.1)

Tanque de zona con Muro de Coral y Caparazón. Su movilidad reducida y la debilidad al fuego evitan
que sea un muro inmóvil imbatible: puede aguantar, pero no perseguir. Ideal para bosses y para
enseñar al jugador que la defensa también tiene coste.

### Bruma Tejida (Uncommon, no v0.1)

Evasion y engaño. Velo y Doble Falso crean decisiones falsas; Susurro castiga a quienes atacan a
ciegas. Su daño casi nulo y la dispersión por viento/área la hacen dependiente de un equipo que
aproveche la confusión. No debe poder matar sola.

### Eco Roto (Uncommon, no v0.1)

Daño en cono, aturdimiento y detección. Oído Absoluto la convierte en una excelente herramienta de
tripulación contra emboscadas. El ruido la delata y recibe daño extra sónico: cuanto más fuerte
golpea, más fácil es localizarla.

### Vendaval (Rare, no v0.1)

Movilidad aérea y control con Torbellino. Es la fruta más frágil del catálogo: si falla la
reposición o pelea en un espacio cerrado, pierde casi todo su valor. En mar abierto y mapas
verticales debe ser difícil de atrapar.

### Ceniza Fría (Rare, no v0.1)

Zona y desgaste. Nube de Ceniza y Aliento Gris reducen curación y visión, mientras el Constructo
Yermo da un cuerpo extra. La ausencia de curación mágica y la fragilidad de sus constructos frente
al agua la obligan a jugar a distancia media.

### Fulgor Ciego (Epic, no v0.1)

Control por ceguera y daño en línea con Lanza Solar. Destello es fuerte en grupo pero la deslumbra
de cerca, y en oscuridad pierde potencia. Es una fruta de iniciación: abre peleas, pero no las
sostiene sola.

### Quimera Herida (Epic, no v0.1)

Híbrido de daño, defensa y movilidad. Su potencia está limitada por la mutación aleatoria: puede
dar una ventana excelente o dejarla en desventaja. Es la fruta de mayor variabilidad del catálogo
y debe balancearse por la media, no por el mejor resultado posible.

### Tundra Sepulta (Legendary, no v0.1)

Control de zona de larga duración y un sellado potente con Sepultura Glacial. El calor y las islas
volcánicas la castigan con cooldowns más largos. Su diseño busca ser un ancla de equipo: fuerte
para iniciar y dividir, mala para perseguir o para peleas cortas.

### Abismo (Mythic, no v0.1)

Gravedad, daño que ignora defensa y teletransporte corto. Es la fruta con más herramientas, pero
también la más cara de usar: consume vida, tiene cooldowns largos y reduce la curación recibida.
Su techo alto se paga con una gestión de recursos constante; nunca debe ser una elección sin
riesgo.

## Interacciones de balance

- **Agua** apaga Brasa Errante, deshidrata a Salitre Ácido y potencia a Marea Hueca.
- **Calor** derrite Tundra Sepulta y castiga a Ceniza Fría.
- **Viento y áreas** dispersan Bruma Tejida; **sonido** castiga a Eco Roto.
- **Luz** de Fulgor Ciego sufre en oscuridad; **oscuridad** no anula su daño, solo su control.
- **Gravedad** de Abismo y **sellado** de Tundra Sepulta son los mejores contra movilidad, pero
  ambos tienen cooldowns que dejan ventanas claras de contraataque.
