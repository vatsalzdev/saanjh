# Asset inventory

All game artwork is bundled, so every game works offline. Files live in
`assets/images/objects/` and are referenced only through `GameObject.assetPath`
(via `AssetCatalog`). Swapping an image is a file replacement; no code changes
are needed.

## Illustrations

- Source: [OpenMoji](https://openmoji.org/), colour set, 618x618 PNG.
- License: Creative Commons Attribution-ShareAlike 4.0 International
  (CC BY-SA 4.0). Full text: `assets/licenses/OpenMoji-LICENSE.txt`.
- Attribution is also shown in the in-app About screen and in `LICENSES.md`.
- Some OpenMoji pictures are close approximations of Indian household objects
  (for example, the tawa uses the cooking-pan picture). These are clearly
  marked as placeholders and can be replaced with original artwork without
  touching code.

| Object ID | English label | Category | Tier | OpenMoji source |
|---|---|---|---|---|
| `tawa` | Tawa | Kitchen | Easy | [U+1F373](https://openmoji.org/library/emoji-1F373/) |
| `lota` | Lota | Kitchen | Easy | [U+1F3FA](https://openmoji.org/library/emoji-1F3FA/) |
| `thali` | Thali | Kitchen | Easy | [U+1F37D](https://openmoji.org/library/emoji-1F37D/) |
| `chai_cup` | Chai cup | Kitchen | Easy | [U+2615](https://openmoji.org/library/emoji-2615/) |
| `spoon` | Spoon | Kitchen | Easy | [U+1F944](https://openmoji.org/library/emoji-1F944/) |
| `pot` | Pot | Kitchen | Medium | [U+1F372](https://openmoji.org/library/emoji-1F372/) |
| `kettle` | Kettle | Kitchen | Medium | [U+1FAD6](https://openmoji.org/library/emoji-1FAD6/) |
| `bowl` | Bowl | Kitchen | Easy | [U+1F963](https://openmoji.org/library/emoji-1F963/) |
| `toothbrush` | Toothbrush | Bathroom | Easy | [U+1FAA5](https://openmoji.org/library/emoji-1FAA5/) |
| `soap` | Soap | Bathroom | Easy | [U+1F9FC](https://openmoji.org/library/emoji-1F9FC/) |
| `bathtub` | Bathtub | Bathroom | Medium | [U+1F6C1](https://openmoji.org/library/emoji-1F6C1/) |
| `shower` | Shower | Bathroom | Medium | [U+1F6BF](https://openmoji.org/library/emoji-1F6BF/) |
| `mirror` | Mirror | Bathroom | Medium | [U+1FA9E](https://openmoji.org/library/emoji-1FA9E/) |
| `comb` | Comb | Bathroom | Easy | [U+1FAAE](https://openmoji.org/library/emoji-1FAAE/) |
| `bed` | Bed | Bedroom | Easy | [U+1F6CF](https://openmoji.org/library/emoji-1F6CF/) |
| `lamp` | Lamp | Bedroom | Easy | [U+1F4A1](https://openmoji.org/library/emoji-1F4A1/) |
| `alarm_clock` | Alarm clock | Bedroom | Medium | [U+23F0](https://openmoji.org/library/emoji-23F0/) |
| `window` | Window | Bedroom | Easy | [U+1FA9F](https://openmoji.org/library/emoji-1FA9F/) |
| `door` | Door | Bedroom | Easy | [U+1F6AA](https://openmoji.org/library/emoji-1F6AA/) |
| `television` | Television | Living room | Easy | [U+1F4FA](https://openmoji.org/library/emoji-1F4FA/) |
| `chair` | Chair | Living room | Easy | [U+1FA91](https://openmoji.org/library/emoji-1FA91/) |
| `book` | Book | Living room | Medium | [U+1F4D6](https://openmoji.org/library/emoji-1F4D6/) |
| `telephone` | Telephone | Living room | Medium | [U+260E](https://openmoji.org/library/emoji-260E/) |
| `shirt` | Shirt | Clothing | Easy | [U+1F455](https://openmoji.org/library/emoji-1F455/) |
| `saree` | Saree | Clothing | Medium | [U+1F97B](https://openmoji.org/library/emoji-1F97B/) |
| `kurta` | Kurta | Clothing | Medium | [U+1F9E5](https://openmoji.org/library/emoji-1F9E5/) |
| `shoe` | Shoe | Clothing | Easy | [U+1F45E](https://openmoji.org/library/emoji-1F45E/) |
| `sandal` | Sandal | Clothing | Easy | [U+1FA74](https://openmoji.org/library/emoji-1FA74/) |
| `scarf` | Scarf | Clothing | Medium | [U+1F9E3](https://openmoji.org/library/emoji-1F9E3/) |
| `handbag` | Handbag | Clothing | Medium | [U+1F45C](https://openmoji.org/library/emoji-1F45C/) |
| `apple` | Apple | Fruit | Easy | [U+1F34E](https://openmoji.org/library/emoji-1F34E/) |
| `banana` | Banana | Fruit | Easy | [U+1F34C](https://openmoji.org/library/emoji-1F34C/) |
| `mango` | Mango | Fruit | Easy | [U+1F96D](https://openmoji.org/library/emoji-1F96D/) |
| `orange` | Orange | Fruit | Easy | [U+1F34A](https://openmoji.org/library/emoji-1F34A/) |
| `grapes` | Grapes | Fruit | Easy | [U+1F347](https://openmoji.org/library/emoji-1F347/) |
| `watermelon` | Watermelon | Fruit | Easy | [U+1F349](https://openmoji.org/library/emoji-1F349/) |
| `tomato` | Tomato | Vegetable | Easy | [U+1F345](https://openmoji.org/library/emoji-1F345/) |
| `brinjal` | Brinjal | Vegetable | Easy | [U+1F346](https://openmoji.org/library/emoji-1F346/) |
| `carrot` | Carrot | Vegetable | Easy | [U+1F955](https://openmoji.org/library/emoji-1F955/) |
| `corn` | Corn | Vegetable | Easy | [U+1F33D](https://openmoji.org/library/emoji-1F33D/) |
| `potato` | Potato | Vegetable | Easy | [U+1F954](https://openmoji.org/library/emoji-1F954/) |
| `cat` | Cat | Animal | Easy | [U+1F431](https://openmoji.org/library/emoji-1F431/) |
| `dog` | Dog | Animal | Easy | [U+1F436](https://openmoji.org/library/emoji-1F436/) |
| `cow` | Cow | Animal | Easy | [U+1F42E](https://openmoji.org/library/emoji-1F42E/) |
| `elephant` | Elephant | Animal | Easy | [U+1F418](https://openmoji.org/library/emoji-1F418/) |
| `parrot` | Parrot | Animal | Easy | [U+1F99C](https://openmoji.org/library/emoji-1F99C/) |
| `fish` | Fish | Animal | Easy | [U+1F41F](https://openmoji.org/library/emoji-1F41F/) |
| `flower` | Flower | Garden / outdoor | Easy | [U+1F33C](https://openmoji.org/library/emoji-1F33C/) |
| `tree` | Tree | Garden / outdoor | Easy | [U+1F333](https://openmoji.org/library/emoji-1F333/) |
| `diya` | Diya | Garden / outdoor | Medium | [U+1FA94](https://openmoji.org/library/emoji-1FA94/) |
| `hand_fan` | Hand fan | Garden / outdoor | Medium | [U+1FAAD](https://openmoji.org/library/emoji-1FAAD/) |
| `umbrella` | Umbrella | Garden / outdoor | Easy | [U+2602](https://openmoji.org/library/emoji-2602/) |
| `bicycle` | Bicycle | Garden / outdoor | Medium | [U+1F6B2](https://openmoji.org/library/emoji-1F6B2/) |

## Demo family photos

Demo family portraits use OpenMoji face pictures (`assets/images/family/`) and
are labelled "Demo data" in the app. They are not photos of real people and must
be replaced by consented caregiver-supplied photos in real use.

## Fonts

Noto Sans (Regular, Medium, SemiBold, Bold) is bundled in `assets/fonts/`.
License: SIL Open Font License 1.1. Full text:
`assets/licenses/NotoSans-OFL.txt`.

## Audio

Three original, gently synthesised instrumental loops ship in `assets/audio/`:
`morning_raag.wav`, `evening_gentle.wav` and `garden_breeze.wav`. They are
original works created for this project and released under CC0 1.0; no
third-party music is used. The inventory is complete.
