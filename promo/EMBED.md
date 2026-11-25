# Sim Beacon — promo video assets & how to embed

Built from the 23 Nov screen recordings + one establishing camera clip. All silent
(captioned on-screen), navy-matched to the site, H.264 + faststart (web-ready).

## Files
- **sim-beacon-hero-loop.mp4** (~15s, 1.6 MB) — sim → synced payoff → branding. For the top-of-page hero. Loops cleanly (navy fade at both ends).
- **sim-beacon-hero-loop.webm** (~1.4 MB) — same, VP9, for browsers that prefer it.
- **sim-beacon-demo.mp4** (~33s, 6.5 MB) — full story: hook → "no GPS" → Sim Beacon transmitting → payoff → "no cables" → branding. For a "See it in action" section.
- **sim-beacon-poster.jpg** — poster/still (the payoff frame), for the video `poster`.

## Hero loop (autoplay, muted, looping) — top of page
```html
<video class="hero-video" autoplay muted loop playsinline
       poster="promo/sim-beacon-poster.jpg">
  <source src="promo/sim-beacon-hero-loop.webm" type="video/webm">
  <source src="promo/sim-beacon-hero-loop.mp4"  type="video/mp4">
</video>
```
Notes: `muted` + `playsinline` are required for iOS/Chrome autoplay. Keep it muted —
the captions carry it.

## Full demo (click-to-play, in a "See it work" section)
```html
<video class="demo-video" controls playsinline preload="none"
       poster="promo/sim-beacon-poster.jpg">
  <source src="promo/sim-beacon-demo.mp4" type="video/mp4">
</video>
```

## Captions / beats (for reference)
Hook: "Your simulator knows exactly where it is." → Problem: "But your EFB has no GPS
— no moving map." → Solution: "Sim Beacon reads the position, sends it over Wi-Fi." →
Payoff: "Now your EFB moves with the sim — live." / "ForeFlight · FliteDeck Pro ·
Garmin Pilot" → Non-invasive: "No cables. No changes to your simulator." → Branding.

## Known limitations (v1)
- The establishing (camera) shot still reads slightly warm; colour-corrected but not perfect.
- The sim's test chrome (speed slider / Operator-400 picker) is masked out in the hook.
- Payoff uses the dropout-free window (B t=26–47, steady 1,003 kts); the earlier
  speed-spike seconds were avoided. Those dropouts are the separate bug to chase
  (the ForeFlight-Lite receiver idea).

## Rebuild
Scripts in the session scratchpad: `build_demo.sh`, `build_loop.sh`, `rendertext.swift`
(renders caption/label/branding PNGs, since this ffmpeg lacks drawtext).
