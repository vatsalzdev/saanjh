# Daybreak: Design System for a Dementia Care App (v2)

A bright, clear-sky look: pale mist backgrounds, deep cobalt actions, sunny butter accents. Big sticker-like blocks with a hard colored edge. One job and one obvious next step per screen.

## 1. Principles
1. One primary action per screen; everything else is quieter and lower.
2. Errorless: wrong answers fade, the right one glows with a check. No red, no X, no buzzer, no "wrong".
3. Same place, same name: nav and button labels never move or change.
4. Nothing under 20px. Targets 64px (48px absolute minimum), 16px apart.
5. Never color alone: state is also shape, icon, or word.
6. No `#FFFFFF` or `#000000` anywhere.

## 2. Color
| Token | Hex | Use |
|---|---|---|
| `--bg` | `#E8EEF0` | App background (pale mist) |
| `--surface` | `#F7F5EE` | Cards, sheets (warm paper) |
| `--sunk` | `#D9E2E6` | Wells, empty calendar days |
| `--line` | `#BFCCD3` | Card edges, dividers |
| `--ink` | `#1E2B3C` | Text primary (11.6:1 on bg) |
| `--ink-2` | `#46566A` | Text secondary (6.4:1 on bg) |
| `--primary` | `#2F55A4` | Primary action (cobalt) |
| `--primary-edge` | `#1E3A75` | Primary shadow |
| `--on-primary` | `#F7F5EE` | Text on primary (6.9:1) |
| `--secondary` | `#F3D98B` | Secondary action (butter), ink text |
| `--secondary-edge` | `#CDB05A` | Secondary shadow |
| `--success` | `#5E9E75` | Correct glow, played days, streak |
| `--success-edge` | `#3F7655` | Success shadow, check icon |
| `--warning` | `#E8B84A` | Gentle notices, "Okay" mood |
| `--danger` | `#A85A4A` | Delete only (muted clay) |
| `--danger-edge` | `#7B3E31` | Danger shadow |

Game colors (ink text on all): Memory Recall `#9CAAE3` / edge `#6D7CC0`; What's Missing? `#F2D27A` / `#CBA640`; Where Does It Belong? `#8FCDB2` / `#5FA383`; Who Is This? `#F2AB92` / `#C97E63`; Odd One Out `#C9A9DE` / `#9C7BB5`.
Moods: Happy `#5E9E75`, Okay `#E8B84A`, Sad `#9CAAE3` (never red).

## 3. Typography
**Baloo 2** (headings, buttons, numbers) + **Lexend** (body; designed to improve reading speed and comfort). Google Fonts: `Baloo+2:wght@600;700`, `Lexend:wght@400;500;600`.

| Style | Font | Size / Line | Weight |
|---|---|---|---|
| Display | Baloo 2 | 48 / 52 | 700 |
| Heading 1 | Baloo 2 | 40 / 46 | 700 |
| Heading 2 | Baloo 2 | 32 / 38 | 600 |
| Body | Lexend | 20 / 32 | 500 |
| Body large (Memory Lane captions) | Lexend | 24 / 36 | 500 |
| Button | Baloo 2 | 24 / 28 | 700 |

Sentence case. Left-aligned; centered only for game prompts and captions.

## 4. Shape and depth
Radii: cards 28, buttons 26, chips 20. Spacing: 8/16/24/32/48; screen padding 20-24.
Block shadow = hard edge in a darker tone + soft ambient.
- Rest: `0 6px 0 EDGE, 0 14px 22px rgba(30,43,60,.14)`
- Pressed: `translateY(4px)`, `0 2px 0 EDGE, 0 4px 8px rgba(30,43,60,.12)`, 120ms

## 5. Components
### Primary button
```css
.btn-primary{min-height:64px;padding:0 32px;width:100%;border:0;border-radius:26px;
 font:700 24px/28px 'Baloo 2',sans-serif;color:#F7F5EE;background:#2F55A4;
 box-shadow:0 6px 0 #1E3A75,0 14px 22px rgba(30,43,60,.14);transition:transform .12s,box-shadow .12s}
.btn-primary:active{transform:translateY(4px);box-shadow:0 2px 0 #1E3A75,0 4px 8px rgba(30,43,60,.12)}
.btn-primary:focus-visible{outline:4px solid #E8B84A;outline-offset:4px}
```
Secondary: `#F3D98B`, edge `#CDB05A`, ink text. Danger: `#A85A4A`, edge `#7B3E31`, only for Delete, always behind a confirm sheet where "Keep my profile" is primary.

Flutter:
```dart
Container(height:64, padding:EdgeInsets.symmetric(horizontal:32),
 decoration:BoxDecoration(color:Color(0xFF2F55A4), borderRadius:BorderRadius.circular(26),
  boxShadow:[BoxShadow(color:Color(0xFF1E3A75), offset:Offset(0,6)),
             BoxShadow(color:Color(0x241E2B3C), offset:Offset(0,14), blurRadius:22)]),
 child:Text('Play', style:GoogleFonts.baloo2(fontSize:24,height:28/24,fontWeight:FontWeight.w700,color:Color(0xFFF7F5EE))));
```
### Game tile card
```css
.game-tile{display:grid;grid-template-columns:72px 1fr;gap:16px;align-items:center;min-height:104px;padding:14px;
 background:#F7F5EE;border-radius:28px;box-shadow:0 6px 0 var(--game-edge),0 14px 22px rgba(30,43,60,.12)}
.game-tile .plate{width:72px;height:72px;border-radius:20px;background:var(--game);font-size:38px;display:grid;place-items:center}
.game-tile h3{font:700 26px/30px 'Baloo 2';color:#1E2B3C;margin:0}
.game-tile p{font:500 20px/26px 'Lexend';color:#46566A;margin:0}
```
The tile's bottom edge takes the game's edge color, so each game is recognizable by color.
### Answer option (errorless)
Default: surface block, 120px tall. Wrong: opacity .4, shadow removed, nothing else. Correct: 4px `--success` ring, slow glow (2.4s x2), small check, text "This one. Let's keep going." Reduced-motion: ring only.
### Large header
```css
.header{padding:40px 24px 20px;background:#E8EEF0}
.title{font:700 40px/46px 'Baloo 2';color:#1E2B3C;margin:0}
.sub{font:500 20px/32px 'Lexend';color:#46566A;margin:6px 0 0}
```
Home header is a sky card (illustrated sun and hills that shift with time of day) holding the Display greeting.

## 6. Layouts
- Onboarding: one question per screen, 3 progress pills, big stepper or option blocks, one "Next" button.
- Home: sky greeting card, mood row (3 round faces + words), "Play today's game", streak + week row, floating nav.
- Games: five tiles in one column. In-game: prompt, 2-4 options, no timer or live score, "Skip" as a quiet secondary.
- Memory Lane: large framed picture, caption in Body large, position pills, "Next picture".
- Profile: initial avatar, three read-only rows, "Edit" (secondary), then "Delete" (danger) 32px lower.
- Nav: floating pill, 4 items (Home, Games, Memories, Me), 20px labels, active item filled butter.

## 7. Voice
Warm, short, present tense. Never "wrong", "incorrect", "failed", "try again". Use "This one.", "Let's look at this one.", "Nice work today."
