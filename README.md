# Feedback Assessment Dashboard

A real-time feedback intelligence dashboard built exclusively on the **Cloudflare Developer Platform** — Workers, D1, and Workers AI. It aggregates user feedback from multiple sources, auto-classifies every signal with AI, and surfaces insights at three different levels of detail depending on who's reading.

---

## What It Does

Most teams treat feedback as a support queue — reactive and siloed. This dashboard treats it as a structured signal layer, organised the same way your product is (by product and category), and presented at the right level of detail for each audience.

- **Risk Meter (1–10)** — An aggregate health score across all feedback categories for the selected product. Turns a pile of tickets into a single number you can act on.
- **Per-product category cards** — Each card shows signal volume, urgency, a live trend sparkline, and a score circle. Cards expand into a full detail panel.
- **Three views of the same data**
  - **Developer View** — Root cause analysis, estimated fix times, source breakdown, and a recommended engineering action.
  - **Executive View** — Impact level, open/resolved status, and a one-line recommendation suitable for a stakeholder update.
  - **User View** — Plain-English status card: what's working, what's broken, and what users can do in the meantime.
- **DAU alongside signal counts** — Engineering and product context in the same screen, so risk is always relative to active usage.
- **Product switcher** — One dropdown to switch across 7 products. Every KPI, card, and detail panel re-renders instantly.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Compute | Cloudflare Workers |
| Database | Cloudflare D1 (SQLite at the edge) |
| AI classification | Cloudflare Workers AI (`@cf/meta/llama-3-8b-instruct`) |
| Static frontend | Vanilla HTML / CSS / JS (no framework) |
| Config | Wrangler (`wrangler.toml`) |

No Node.js server. No external APIs. No third-party UI libraries. Everything runs on Cloudflare's global network.

---

## Project Structure

```
feedback-dashboard/
├── src/
│   └── index.js          # Cloudflare Worker — API routes + AI analysis
├── public/
│   └── index.html        # Production dashboard (fetches from live Worker)
├── preview.html          # Standalone prototype — runs in any browser, no backend needed
├── schema.sql            # D1 schema + 20 realistic seed rows
└── wrangler.toml         # Cloudflare project config
```

---

## API Routes

| Method | Path | Description |
|---|---|---|
| `GET` | `/api/feedback` | Returns all feedback rows ordered by date |
| `POST` | `/api/submit` | Accepts `{ source, content }`, inserts row, runs AI analysis, returns enriched result |
| `GET` | `/` | Serves `public/index.html` via the ASSETS binding |

The Worker inserts a neutral placeholder (`sentiment: 50, theme: 'other', urgency: 'medium'`) immediately, then calls Workers AI to overwrite it. If AI fails, the placeholder stays — submission is never blocked.

---

## AI Classification

Every submitted feedback item is automatically classified by `@cf/meta/llama-3-8b-instruct`:

```json
{
  "sentiment": 23,
  "theme": "auth",
  "urgency": "high"
}
```

- **Sentiment** — integer 0–100 (0 = extremely negative, 100 = extremely positive)
- **Theme** — one of `auth`, `api`, `docs`, `ui`, `performance`, `billing`, `other`
- **Urgency** — one of `low`, `medium`, `high`

The model is prompted to return raw JSON only. The Worker uses a regex fallback to extract the JSON object if the model wraps it in prose, and validates all values before writing to D1.

---

## Database Schema

```sql
CREATE TABLE feedback (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  source     TEXT NOT NULL,
  content    TEXT NOT NULL,
  sentiment  INTEGER DEFAULT 50,
  theme      TEXT    DEFAULT 'other',
  urgency    TEXT    DEFAULT 'medium',
  status     TEXT    DEFAULT 'open',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

---

## Local Preview (No Cloudflare Required)

Open `preview.html` directly in any browser — no server, no credentials, no deployment.

It contains all mock data inline and uses a local `simulateAI()` function (keyword matching) in place of Workers AI. Everything — product switching, expanding cards, tab views, Risk Meter — works fully offline.

```bash
# Or serve it on port 8081
python3 -m http.server 8081
# Then open: http://localhost:8081/preview.html
```

---

## Deploying to Cloudflare

### 1. Create the D1 database

```bash
npx wrangler d1 create feedback-db
```

Copy the `database_id` from the output and paste it into `wrangler.toml`.

### 2. Apply the schema

```bash
npx wrangler d1 execute feedback-db --file=schema.sql
```

### 3. Deploy the Worker

```bash
npx wrangler deploy
```

### 4. Submit feedback via the API

```bash
curl -X POST https://<your-worker>.workers.dev/api/submit \
  -H "Content-Type: application/json" \
  -d '{"source":"github","content":"OAuth login fails silently on mobile Safari"}'
```

---

## Products Covered (in the Prototype)

| Key | Product |
|---|---|
| All Products | Cross-product aggregate view |
| Nexus | Web Dashboard |
| Atlas | API Platform |
| Fortress | Auth and Security |
| Orbit | Mobile |
| Vault | Billing and Finance |
| Relay | Notifications and Export |

Each product has 4 feedback categories with independent scores, trend data, urgency levels, and detailed analysis across all three views.

---

## License

MIT
