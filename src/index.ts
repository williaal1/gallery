import LOGIN_HTML from "./pages/login.html";
import TIMELINE_HTML from "./pages/timeline.html";
import USER_HTML from "./pages/user.html";

export interface Env {
  DB: D1Database;
  JWT_SECRET: string;
  RESEND_API_KEY: string;
}

// --- Crypto helpers ---

async function hashPassword(password: string, salt: string): Promise<string> {
  const enc = new TextEncoder();
  const keyMaterial = await crypto.subtle.importKey(
    "raw",
    enc.encode(password),
    "PBKDF2",
    false,
    ["deriveBits"]
  );
  const bits = await crypto.subtle.deriveBits(
    { name: "PBKDF2", salt: enc.encode(salt), iterations: 10000, hash: "SHA-256" },
    keyMaterial,
    256
  );
  return btoa(String.fromCharCode(...new Uint8Array(bits)));
}

async function verifyPassword(password: string, salt: string, hash: string): Promise<boolean> {
  const computed = await hashPassword(password, salt);
  return computed === hash;
}

function generateSalt(): string {
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  return btoa(String.fromCharCode(...bytes));
}

async function signJWT(username: string, secret: string): Promise<string> {
  const header = btoa(JSON.stringify({ alg: "HS256", typ: "JWT" }));
  const payload = btoa(JSON.stringify({ sub: username, exp: Math.floor(Date.now() / 1000) + 86400 * 7 }));
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey("raw", enc.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const sig = await crypto.subtle.sign("HMAC", key, enc.encode(`${header}.${payload}`));
  const signature = btoa(String.fromCharCode(...new Uint8Array(sig)));
  return `${header}.${payload}.${signature}`;
}

async function verifyJWT(token: string, secret: string): Promise<string | null> {
  try {
    const [header, payload, signature] = token.split(".");
    if (!header || !payload || !signature) return null;
    const enc = new TextEncoder();
    const key = await crypto.subtle.importKey("raw", enc.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["verify"]);
    const sigBytes = Uint8Array.from(atob(signature), c => c.charCodeAt(0));
    const valid = await crypto.subtle.verify("HMAC", key, sigBytes, enc.encode(`${header}.${payload}`));
    if (!valid) return null;
    const data = JSON.parse(atob(payload));
    if (data.exp < Math.floor(Date.now() / 1000)) return null;
    return data.sub;
  } catch {
    return null;
  }
}

// --- Auth middleware ---

async function authenticate(request: Request, env: Env): Promise<string | null> {
  const auth = request.headers.get("Authorization");
  if (!auth?.startsWith("Bearer ")) return null;
  return verifyJWT(auth.slice(7), env.JWT_SECRET);
}

// --- Helpers ---

function json(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

function html(content: string, status = 200): Response {
  return new Response(content, { status, headers: { "Content-Type": "text/html;charset=UTF-8" } });
}

function esc(s: string): string {
  return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

function fontSize(charCount: number): string {
  const size = 2.5 - (charCount / 512) * 1.75;
  return Math.max(0.75, Math.min(2.5, size)) + "rem";
}

function formatDate(iso: string): string {
  return new Date(iso).toLocaleDateString("en-US", { year: "numeric", month: "long", day: "numeric" });
}

// --- Router ---

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    const method = request.method;
    const path = url.pathname;

    // POST /api/check
    if (method === "POST" && path === "/api/check") {
      const body = await request.json() as { username?: string; password?: string };
      if (!body.username || !body.password) return json({ status: "error" }, 400);

      const user = await env.DB.prepare("SELECT password_hash, salt FROM users WHERE username = ?").bind(body.username).first<{ password_hash: string; salt: string }>();
      if (!user) return json({ status: "available" });

      const valid = await verifyPassword(body.password, user.salt, user.password_hash);
      return json({ status: valid ? "valid" : "invalid" });
    }

    // POST /api/join
    if (method === "POST" && path === "/api/join") {
      const body = await request.json() as { username?: string; password?: string };
      if (!body.username || !body.password) return json({ error: "Username and password required" }, 400);

      const existing = await env.DB.prepare("SELECT password_hash, salt FROM users WHERE username = ?").bind(body.username).first<{ password_hash: string; salt: string }>();

      if (existing) {
        const valid = await verifyPassword(body.password, existing.salt, existing.password_hash);
        if (!valid) return json({ error: "Invalid password" }, 401);
        const token = await signJWT(body.username, env.JWT_SECRET);
        return json({ token });
      }

      const salt = generateSalt();
      const hash = await hashPassword(body.password, salt);
      const now = new Date().toISOString();
      await env.DB.prepare(
        "INSERT INTO users (username, password_hash, salt, handle, display_name, bio, post, post_timestamp, created_at) VALUES (?, ?, ?, ?, ?, '', '', NULL, ?)"
      ).bind(body.username, hash, salt, body.username, body.username, now).run();

      const token = await signJWT(body.username, env.JWT_SECRET);
      return json({ token });
    }

    // GET /api/me
    if (method === "GET" && path === "/api/me") {
      const username = await authenticate(request, env);
      if (!username) return json({ error: "Unauthorized" }, 401);

      const user = await env.DB.prepare(
        "SELECT username, handle, display_name, bio, post, post_timestamp, created_at FROM users WHERE username = ?"
      ).bind(username).first();
      if (!user) return json({ error: "User not found" }, 404);

      const likes = await env.DB.prepare("SELECT COUNT(*) as count FROM likes WHERE target = ?").bind(username).first<{ count: number }>();
      return json({ ...user, like_count: likes?.count ?? 0 });
    }

    // POST /api/post
    if (method === "POST" && path === "/api/post") {
      const username = await authenticate(request, env);
      if (!username) return json({ error: "Unauthorized" }, 401);

      const body = await request.json() as { text?: string; email?: string };
      if (!body.text && body.text !== "") return json({ error: "Text required" }, 400);
      if (body.text.length > 512) return json({ error: "Post exceeds 512 characters" }, 400);

      // Read old post + like count for email export
      const oldData = await env.DB.prepare(
        "SELECT post, post_timestamp FROM users WHERE username = ?"
      ).bind(username).first<{ post: string; post_timestamp: string | null }>();
      const likes = await env.DB.prepare("SELECT COUNT(*) as count FROM likes WHERE target = ?").bind(username).first<{ count: number }>();
      const likeCount = likes?.count ?? 0;

      // Send email if requested
      if (body.email && oldData?.post) {
        await fetch("https://api.resend.com/emails", {
          method: "POST",
          headers: { Authorization: `Bearer ${env.RESEND_API_KEY}`, "Content-Type": "application/json" },
          body: JSON.stringify({
            from: "Gallery <gallery@updates.gallery.app>",
            to: body.email,
            subject: "Your Gallery post",
            text: `Your post (${likeCount} likes):\n\n${oldData.post}\n\nPosted: ${oldData.post_timestamp}`,
          }),
        });
      }

      // Delete likes, update post
      await env.DB.prepare("DELETE FROM likes WHERE target = ?").bind(username).run();
      const now = new Date().toISOString();
      await env.DB.prepare("UPDATE users SET post = ?, post_timestamp = ? WHERE username = ?").bind(body.text, now, username).run();

      return json({ post: body.text, post_timestamp: now });
    }

    // GET /api/timeline
    if (method === "GET" && path === "/api/timeline") {
      const username = await authenticate(request, env);
      if (!username) return json({ error: "Unauthorized" }, 401);

      const before = url.searchParams.get("before") || new Date().toISOString();
      const posts = await env.DB.prepare(
        "SELECT u.username, u.handle, u.display_name, u.post, u.post_timestamp, LENGTH(u.post) as char_count FROM users u WHERE u.post != '' AND u.post_timestamp <= ? ORDER BY u.post_timestamp DESC LIMIT 64"
      ).bind(before).all<{ username: string; handle: string; display_name: string; post: string; post_timestamp: string; char_count: number }>();

      const results = [];
      for (const p of posts.results) {
        const entry: Record<string, unknown> = {
          username: p.username,
          handle: p.handle,
          display_name: p.display_name,
          post: p.post,
          post_timestamp: p.post_timestamp,
          char_count: p.char_count,
        };
        if (p.username === username) {
          const likes = await env.DB.prepare("SELECT COUNT(*) as count FROM likes WHERE target = ?").bind(username).first<{ count: number }>();
          entry.like_count = likes?.count ?? 0;
        }
        results.push(entry);
      }

      return json({ posts: results });
    }

    // POST /api/like/:username
    if (method === "POST" && path.startsWith("/api/like/")) {
      const liker = await authenticate(request, env);
      if (!liker) return json({ error: "Unauthorized" }, 401);

      const target = path.slice("/api/like/".length);
      if (!target) return json({ error: "Target required" }, 400);

      try {
        await env.DB.prepare("INSERT INTO likes (liker, target) VALUES (?, ?)").bind(liker, target).run();
      } catch {
        // UNIQUE constraint — already liked, silently succeed
      }

      return json({ ok: true });
    }

    // PATCH /api/profile
    if (method === "PATCH" && path === "/api/profile") {
      const username = await authenticate(request, env);
      if (!username) return json({ error: "Unauthorized" }, 401);

      const body = await request.json() as { handle?: string; display_name?: string; bio?: string };
      if (body.bio && body.bio.length > 1024) return json({ error: "Bio exceeds 1024 characters" }, 400);

      const updates: string[] = [];
      const values: string[] = [];
      if (body.handle !== undefined) { updates.push("handle = ?"); values.push(body.handle); }
      if (body.display_name !== undefined) { updates.push("display_name = ?"); values.push(body.display_name); }
      if (body.bio !== undefined) { updates.push("bio = ?"); values.push(body.bio); }

      if (updates.length === 0) return json({ error: "No fields to update" }, 400);

      values.push(username);
      await env.DB.prepare(`UPDATE users SET ${updates.join(", ")} WHERE username = ?`).bind(...values).run();

      const user = await env.DB.prepare(
        "SELECT username, handle, display_name, bio, post, post_timestamp, created_at FROM users WHERE username = ?"
      ).bind(username).first();
      return json(user);
    }

    // GET /@:handle — public user page
    if (method === "GET" && path.startsWith("/@")) {
      const handle = path.slice(2);
      const user = await env.DB.prepare(
        "SELECT handle, display_name, bio, post, post_timestamp, created_at FROM users WHERE handle = ?"
      ).bind(handle).first<{ handle: string; display_name: string; bio: string; post: string; post_timestamp: string | null; created_at: string }>();

      if (!user) return html("<html><body style='font-family:monospace;padding:64px;text-align:center'><h1>404</h1><p>User not found</p></body></html>", 404);

      const bioSection = user.bio
        ? `<div class="bio">${esc(user.bio)}</div>`
        : "";
      const postSection = user.post
        ? `<div class="current-post"><div class="post-text" style="font-size:${fontSize(user.post.length)}">${esc(user.post)}</div><p class="post-time">${user.post_timestamp ? formatDate(user.post_timestamp) : ""}</p></div>`
        : `<p class="empty-post">No post yet</p>`;

      const page = USER_HTML
        .replace(/\{\{DISPLAY_NAME\}\}/g, esc(user.display_name))
        .replace(/\{\{HANDLE\}\}/g, esc(user.handle))
        .replace("{{BIO_SECTION}}", bioSection)
        .replace("{{POST_SECTION}}", postSection)
        .replace("{{CREATED_AT}}", formatDate(user.created_at));

      return html(page);
    }

    // GET / — serve join page
    if (method === "GET" && path === "/") {
      return html(LOGIN_HTML);
    }

    // GET /timeline — serve timeline page
    if (method === "GET" && path === "/timeline") {
      return html(TIMELINE_HTML);
    }

    return new Response("Not Found", { status: 404 });
  },
};
