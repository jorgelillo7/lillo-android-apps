# ¿Quién miente? — art and UI pass

Status: **shipped**; kept for the reasoning. "Today" below is the game before the pass.

Bring the app up to the polish of the ad-funded impostor games on the stores, without their ads:
illustrated characters instead of system emoji, one warm brand gradient on a navy night, bigger
type and motion where the game has its moments.

## Today against the bar

The bar is the polished cartoon look of top casual mobile games: glossy 3D-cartoon characters on
big role cards with a coloured backdrop, a pack picker of illustrated tiles, avatars around the
table, a warm orange→red gradient on a dark navy, bold rounded type.

Today every illustration is a system emoji (they look different on every phone and read as
placeholder art), players are a coloured letter, the brand is violet neon and the role card is a
dark box with a thin coloured border.

## Art style

One style for the whole app, anchored on the civilian portrait (drawn first, passed as `--ref` to
every other piece): **glossy 3D-cartoon, memoji-like**: big heads, soft rounded shapes, smooth
gradients and a glossy highlight, warm friendly faces, no outlines. Original characters only: no
real person, no brand, no text. The impostor is told apart by a black domino eye mask and a raised
coat collar (never a hand-held white theatre mask, which is the competitor's mark).

Prompts and post-processing live in `apps/whos-lying/tools/art/illustrations.py`; each image's prompt
is written next to its raw copy so it can be redrawn alike. Pieces go to
`app/src/main/res/drawable-nodpi/` as WebP (lossy with alpha, quality 88):

| Piece | Ids | Size (px) |
|---|---|---|
| Role portraits (reveal card, eliminated card) | `role_civilian` (anchor), `role_impostor`, `role_journalist`, `role_secret` (Mysterious: the same for everyone who does not know their role) | 384×512 |
| Scenes (headers of the round's screens) | `art_home` (also the curtain), `art_debate`, `art_timeup`, `art_vote`, `art_expose`, `art_win_civilians`, `art_win_impostors`, `art_win_journalist`, `art_podium`, `art_packs_empty` | 512×512 |
| Mode badges | `mode_original`, `mode_mysterious`, `mode_chaos` | 192×192 |
| Pack tiles (built-in packs, by pack id; own packs keep their emoji) | `pack_<id>` × 21 | 256×256 |
| App icon art | `icon` (the head), `icon_bubble` (its speech bubble), placed apart by `tools/generate_icon.py` | 1024 raw |

## Colours ("Sunset")

Measured with WCAG contrast, every text pair ≥ 4.5:1.

- **Brand gradient**: `#CF4417 → #C8102E` (white text 4.7:1 at its light end); brand fill
  `#D63A1F` (white 4.7:1).
- **Dark look (navy)**: background `#0B1030` (from `#1D2466` at the top), cards `#161C45`, raised
  `#212A5C`, ink `#F2F0FF`, muted `#AEB3D9`, brand as text `#FF9A4D`.
- **Light look (cream)**: background `#FFF6EE` (from `#FFE3CC`), cards white, raised `#FFE9D9`,
  ink `#121735`, muted `#5A6082`, brand as text `#B4380F`.
- Role colours do not change: civilians turquoise, impostor pink, journalist amber; Go stays green.
- Stages: the reveal and the vote on the sunset gradient; civilians win on blue, impostors win on
  raspberry→plum (`#BE185D → #86198F`), the journalist on amber→brown.

## Every screen

| Screen | Amateur today | Change |
|---|---|---|
| Home | Emoji detective over the title, violet | Key art of the group (`art_home`), sunset hero, navy; entrance motion |
| Welcome dialog | Emoji icon | `art_home` crop as its icon |
| Players | Letter circles, plain input | Initial on a gradient disc per seat (no faces); header with the group art and the count; input with a round + button |
| Game setup | Emoji mode tiles, violet selection | Mode badges (`mode_*`), sunset selection border; brand Start button |
| Modes sheet | Emoji before each mode | Mode badges |
| Pack picker | Emoji tiles, violet ticks | Illustrated tiles (art on a soft round glow), brand selection, turquoise tick |
| Packs list / editor / share / import | Emoji rows | Pack art as the row's leading image; empty state with `art_packs_empty` |
| Settings and About | Core sheet | Takes the new palette through the app's `LilloStyle` only |
| Pass the phone (curtain) | Violet slab, 🤫 emoji | Navy curtain: the player's name big, the group art, a bobbing arrow to drag |
| Reveal card | Dark box, small emoji | Big card: role portrait on a role-coloured radial backdrop, role line and word on a navy panel below; the card turns face up as the curtain passes the peek line, and the portrait pops (both respect "Remove animations"); with large text or a short screen the portrait sits beside the text |
| Countdown | Plain text | Sunset stage, bigger number with a pop |
| Debate / timer / time up | Emoji | `art_debate`, `art_timeup` |
| Drawing | Already custom | New palette |
| Voting | Letter circles, ballot emoji | `art_vote`, gradient initial discs on vote tiles |
| Exposing / eliminated | Emoji | `art_expose`; eliminated shows the role portrait |
| Result | Three emoji | Winner scene (`art_win_*`), confetti on a win |
| Ranking / podium | Letter circles | Gradient initial discs, `art_podium`, confetti |

Core components (`LilloPage`, buttons, sheets, avatar) stay shared and only take the new colours
through the app's `LilloStyle`. All test tags stay as they are.

## Weight

About 50 WebP images, expected under 1 MB in the APK. Measured in the release notes of the pass.
