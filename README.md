# Gallery

One post. Overwritten.

Gallery is a radically minimal posting app. Each user holds exactly one post at a time — posting replaces the previous one. The timeline is a flat list of the 64 most recent posts, font-scaled like newspaper headlines: short posts scream, long posts whisper. No media, no follows, no algorithm. Likes are private. Posts are ephemeral.

**Live:** https://gallery.alextwilliams01.workers.dev

## How it works

- **512 characters max** per post. Your new post overwrites your old one.
- **Font scaling** — post length determines font size. A 2-character post renders as a headline. A 512-character post renders as body text.
- **64 posts per timeline load**, sorted by recency. Time-jump to any past second.
- **Likes are private** — only the post owner sees their count. One like per user per post. Likes reset when the owner posts again.
- **Email export** — optionally email yourself your old post + like count before it disappears.
- **Public profiles** at `/@handle` — display name, bio, current post, member since.

## Architecture

Single Cloudflare Worker (`src/index.ts`) serving both API and frontend HTML. No framework, no build step, no ORM.

- **Runtime:** Cloudflare Workers (free tier)
- **Database:** D1 (edge SQLite) — two tables: `users` and `likes`
- **Auth:** Stateless JWT signed with Web Crypto API, passwords hashed with PBKDF2
- **Email:** Resend API (single fetch call, free tier)
- **Frontend:** Three HTML pages inlined in the Worker, vanilla JS, no framework

## API

| Method | Route | Auth | Purpose |
|--------|-------|------|---------|
| `GET /` | | No | Join page |
| `GET /timeline` | | No | Timeline page (requires JWT in sessionStorage) |
| `GET /@:handle` | | No | Public user page |
| `POST /api/check` | | No | Debounced username+password check |
| `POST /api/join` | | No | Create account or log in, returns JWT |
| `GET /api/timeline` | | Yes | 64 posts before `?before=` timestamp |
| `POST /api/post` | | Yes | Overwrite post, optional email export |
| `POST /api/like/:username` | | Yes | Like a post (idempotent) |
| `PATCH /api/profile` | | Yes | Update handle, display_name, bio |
| `GET /api/me` | | Yes | Own post + private like count |

## Project structure

```
gallery/
├── package.json
├── wrangler.toml
├── tsconfig.json
├── seed.sh              # Populates 64 demo users
├── src/
│   ├── index.ts         # All routes, auth, API logic
│   ├── schema.sql       # D1 table definitions
│   ├── html.d.ts        # TypeScript module declaration for .html imports
│   └── pages/
│       ├── login.html   # Join page
│       ├── timeline.html# Main feed
│       └── user.html    # Public profile (template)
└── .dev.vars            # Local dev secrets (gitignored)
```

## Development

```bash
npm install
npx wrangler d1 execute gallery-db --local --file=src/schema.sql
npx wrangler dev
# → http://localhost:8787
```

Create `.dev.vars` for local secrets:

```
JWT_SECRET=any-local-dev-string
RESEND_API_KEY=re_test_placeholder
```

## Deploy

```bash
npx wrangler d1 execute gallery-db --remote --file=src/schema.sql
npx wrangler secret put JWT_SECRET
npx wrangler secret put RESEND_API_KEY
npx wrangler deploy
```

## Design

IBM Plex Mono. Black and white. Pink hearts. Powers-of-2 spacing. The aesthetic is Monome meets Twen meets Web 1.0 — monospace, high contrast, generous whitespace, one accent color.

Font scaling formula: `font-size = 2.5rem - (char_count / 512) * 1.75rem`, clamped to `[0.75rem, 2.5rem]`.
