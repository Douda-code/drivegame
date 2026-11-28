# Design

## Vision
Small city driving game. Top-down world seen through a windshield; vivid stylized car interior is the hero.

## Decisions
- Engine: LÖVE 11.5 (Lua). Text-only project, fast iteration, easy for AI to edit.
- Buildings: fake-3D via parallax roofs (cheap, reads as 3D from above). Revisit if needed.
- Windshield = scissored rectangle for now; upgrade to stencil/mask for curved shape.
- Camera: north-up, car rotates, slight look-ahead. Alternative: rotate world with car (try later).

## Open questions
- Goal/loop? (delivery, time trial, free roam, chill?)
- Art direction: flat vector, pixel, painterly?
- Interior: fixed view or slight sway/parallax on turns?
