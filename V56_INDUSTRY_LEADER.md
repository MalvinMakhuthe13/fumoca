# FUMOCA V56 — Industry Leader Upgrade

## What this version does that Luma AI, SupaSplat and Kiri Engine cannot

---

## 1. White-Label Engine (`js/modules/whitelabel.js`)
**Gap it closes:** None of the three competitors offer white-label embedding.

Any enterprise client (car dealership, mining company, real estate firm) gets:
- Their own logo + accent colour replacing Fumoca branding
- Custom CTA button ("Book a viewing", "Buy now", "Get a quote") floating in the viewer
- Optional "Powered by FUMOCA" badge (can be hidden for enterprise tier)
- Text watermark
- Usage metering per API key (views, unique domains, timestamps)
- Domain allowlist per key (stops key theft)

**How to use:**
Embed URL: `?apiKey=THEIR_KEY&splatId=XYZ`
OR use the SDK (see below).

**Supabase setup:** Run `EMBED_KEYS_SCHEMA.sql` in your SQL editor.
Create a key: `SELECT fumoca_create_embed_key('Client Name', 'pro');`

---

## 2. Commerce Layer (`js/modules/commerce.js`)
**Gap it closes:** Zero competitors have native in-splat commerce.

- Product price tags anchored to real 3D positions inside the splat
- Product card (image, title, price, description, variant selector, CTA)
- "Add to cart" accumulator with localStorage persistence
- Cart panel with checkout hook
- postMessage to parent frame → connects to ANY external cart system
- Analytics: product views, add-to-cart, buy-now, checkout events

**How products link:** Add hotspots with `type="product"` and these fields:
- `productLabel` — product name
- `productPrice` — price string ("R 2,499" etc.)
- `productImage` — image URL
- `productUrl` — buy/detail page URL
- `ctaLabel` — button text
- `variantOptions` — array of variant strings ["Small","Medium","Large"]

**Checkout webhook:** Listen on parent page:
```js
window.addEventListener('fumoca:checkout', (e) => {
  console.log(e.detail.cart); // send to your cart system
});
```

---

## 3. Cinematic Tour Builder (`js/modules/tour-builder.js`)
**Gap it closes:** Luma AI has static hotspot tours. This is a directed cinema experience.

- Scripted stops with individual camera duration + easing curve
- Title card overlay per stop (title, description, media image, CTA)
- Audio narration per stop
- Progress bar HUD with pause/prev/next/stop controls
- Auto-advance with configurable dwell time per stop
- Loop mode for showroom kiosk display
- `?tour=1` URL param auto-starts on load
- Full JS API: `FumocaTour.start(hotspots, {loop:true})`

**Setup:** Tag hotspots with `type="tour"` and optionally:
- `tourOrder` — sequence number
- `tourDuration` — camera travel time (ms)
- `tourDwell` — time to show title card before advancing (ms)
- `audioUrl` — narration audio
- `ctaLabel` + `ctaLink` — action button per stop

---

## 4. Fumoca Share SDK (`sdk/fumoca-embed.js`)
**Gap it closes:** Competitors require copy-pasting iframes. This is one script tag.

Any external site drops in ONE script tag:
```html
<div id="fumoca-viewer" style="width:100%;height:600px;"></div>
<script
  src="https://yourdomain.com/sdk/fumoca-embed.js"
  data-splat-id="SPLAT_ID"
  data-api-key="API_KEY"
  data-container="fumoca-viewer"
  data-accent="#ff6b00"
  data-cta-label="Buy now"
  data-cta-url="https://shop.com/product"
  data-tour="false"
></script>
```

- Auto-builds iframe with correct `?embed=1&public=1&back=CURRENT_PAGE`
- Back button inside viewer returns user to the embedding page
- Fires postMessage events for cart, checkout, CTA, tour, hotspot
- No iframe URL construction needed by the brand

---

## 5. Splat Health Score & Analytics Dashboard (`js/modules/analytics-dashboard.js`)
**Gap it closes:** No competitor shows owners actionable quality + revenue signals.

Owners see a "◈ Health" button in the topbar (hidden from public).
Clicking opens a dashboard showing:

**Health Score (0–100):**
- Gaussian count quality
- Cleaned % (have you run the edit engine)
- Thumbnail set
- Hotspot count
- Variant saved
- Processing status

**Revenue Readiness flags:**
- Commerce-ready (has product hotspots)
- Tour-ready (has 2+ tour hotspots)
- Embed-ready (published)
- Print-ready (mesh queued)

**Warnings + actionable tips** (e.g. "Add a thumbnail — embeds without one get 4× fewer clicks")

**Quick actions from the panel:**
- Refresh score
- Preview/stop tour
- Copy embed code
- Auto-clean

---

## Files Added
```
js/modules/whitelabel.js          — White-label brand injection + API key validation
js/modules/commerce.js            — In-splat commerce layer (cart, product cards, webhooks)
js/modules/tour-builder.js        — Cinematic tour engine with HUD + title cards
js/modules/analytics-dashboard.js — Health score + revenue readiness dashboard
sdk/fumoca-embed.js               — One-tag SDK for external site embeds
EMBED_KEYS_SCHEMA.sql             — Supabase tables for API keys + usage metering
```

## Files Modified (from V55)
```
viewer.html    — Added 4 new module script tags
```

## Competitive Position After V56

| Feature                      | Fumoca V56 | Luma AI | SupaSplat | Kiri Engine |
|------------------------------|------------|---------|-----------|-------------|
| Real binary splat editing    | ✅         | ❌      | ✅        | ✅          |
| Brush erase (depth-biased)   | ✅         | ❌      | ❌        | ❌          |
| 3D crop cube                 | ✅         | ❌      | ❌        | ❌          |
| White-label embed            | ✅         | ❌      | ❌        | ❌          |
| In-splat commerce            | ✅         | ❌      | ❌        | ❌          |
| Cinematic scripted tours     | ✅         | Partial | ❌        | ❌          |
| One-tag SDK embed            | ✅         | ❌      | ❌        | ❌          |
| API key metering             | ✅         | ❌      | ❌        | ❌          |
| Health score dashboard       | ✅         | ❌      | ❌        | ❌          |
| Nested splat overlays        | ✅         | ❌      | ❌        | ❌          |
| Public viewer lock (3-layer) | ✅         | N/A     | N/A       | N/A         |
| African market focus         | ✅         | ❌      | ❌        | ❌          |
