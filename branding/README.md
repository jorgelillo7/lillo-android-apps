# Branding

Shared identity for the developer profile on Google Play (Play Console → Developer page).

| File | Use | Size |
|---|---|---|
| `developer-profile/developer-icon-512.png` | Developer icon | 512×512 |
| `developer-profile/developer-header-4096x2304.jpg` | Header image | 4096×2304 |

Promotional text (≤ 140 chars, no language tags), as set on Play:
- es: `Desarrollador backend de día; por la noche, apps y juegos Android sencillos, sin anuncios ni rastreo, para jugar en familia y con amigos.`
- en (translation, if a second language is added): `Backend developer by day; by night, simple Android apps and games with no ads or tracking, to play with family and friends.`

The images follow jorgelillo7.github.io's look and show every app and game on Play. They are drawn
from the site's own home by lillorepo's `scripts/site_share_images.py <site checkout> --play <out dir>`
(needs Pillow, fontTools and brotli); redraw them when an app joins the site's shelf, copy them
here under the names above and upload them.
Upload them from a computer, not from iOS Photos (it resizes images and Play rejects the header).
