# Eagle Motors — Mobile App

Premium car rental for every occasion. *Drive with Confidence.*

- `mobile_app_ui.JPG` — 3-screen UI mockup (3072×2048)
- `design/mockup.html` — source of the mockup (re-render with Playwright)
- `lib/` — Flutter app

## Brand
| Token | Hex |
|---|---|
| Eagle Maroon | `#5D0F1D` |
| Coral Signal | `#F55B59` |
| Pure White | `#FFFFFF` |
| Carbon Slate | `#32353A` |

Fonts: Montserrat 800 (display), Inter 400 (body), Lora 500 italic (accent), loaded with `google_fonts`.

## Screens & animations
1. **Splash**: emblem spins and scales in with an elastic curve, a coral ring expands, the wordmark and tagline rise in turn.
2. **Onboarding**: staggered entrance, floating car over a pulsing coral glow, swipeable car carousel with parallax scaling, headline cross-fade, dots that morph to the active page, Get Started button with press-scale and a nudging arrow.
3. **Home**: staggered sections, the car drives in from the left, feature cards pop in, the bell wiggles, service tiles zoom on press, the Book Now button has a shimmer sweep.
4. **Special Offer**: confetti rain, the 20% seal spins in and keeps a slow wobble, Hero car flight from Home, live countdown, promo code flips to "COPIED", heart toggles with a bounce, clock icon ticks.

## Run
Needs Flutter 3.47 or newer (tested on 3.50.3). It uses the `material_ui` package, which replaces `package:flutter/material.dart`.

```bash
flutter pub get
flutter run
```
