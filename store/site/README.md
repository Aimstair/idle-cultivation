# aimstair.app pages for Idle Cultivation

Upload this folder's contents to the root of aimstair.app so the files land at:

| File | URL |
|---|---|
| `app-ads.txt` | https://aimstair.app/app-ads.txt (must be at the domain root, not under /idlecultivation) |
| `idlecultivation/privacy/index.html` | https://aimstair.app/idlecultivation/privacy |
| `idlecultivation/terms/index.html` | https://aimstair.app/idlecultivation/terms |
| `idlecultivation/delete-account/index.html` | https://aimstair.app/idlecultivation/delete-account |
| `idlecultivation/site.css` | shared style |

Play Console: Store settings → Website = https://aimstair.app (AdMob reads app-ads.txt from the developer website's root).
App content → Privacy policy = /privacy; Data safety → account deletion URL = /delete-account.
The game opens /privacy and /terms from Settings (game/lib/app/ui/screens/f67_settings.dart).
