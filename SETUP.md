# Swimmers Progress — setup

A small web app where the coaches log in and track each swimmer's progress through
skill levels (Aquaphobia → Beginner → Intermediate → Advanced). Anyone with the link
can view it; only logged-in coaches can change anything. Data lives in a free Supabase
database, so all devices see the same thing. Installable on a phone like the coaches tracker.

Files in this folder:

| File | What it is |
|---|---|
| `index.html` | the app |
| `config.js` | **you edit this** — your Supabase URL + key |
| `supabase-schema.sql` | run once in Supabase to create the database |
| `sw.js`, `manifest.webmanifest`, `icon-*.png`, `apple-touch-icon.png` | makes it installable as an app |
| `SETUP.md` | this file |

---

## 1. Create the database (Supabase)

1. Go to **supabase.com** → sign up (free) → **New project**.
   - Pick any name (e.g. `swimmers`), set a database password (save it somewhere), pick the closest region.
   - Wait ~2 minutes for it to finish setting up.
2. In the project, open **SQL Editor** (left sidebar) → **New query**.
3. Open `supabase-schema.sql` from this folder, copy the whole thing, paste it into the editor, click **Run**.
   - It creates the tables, the access rules, and seeds the swim levels + checklists.
4. (Optional sanity check) Left sidebar → **Table Editor** → you should see `levels`, `skills`, `swimmers`, `swimmer_skills`, `coaches`, and the `levels`/`skills` tables already filled in.

## 2. Get your keys → put them in `config.js`

1. In Supabase: **Project Settings** (gear icon) → **API**.
2. Copy **Project URL** and the **anon / public** key (the long one — *not* `service_role`).
3. Open `config.js` in this folder and replace the placeholders:
   ```js
   window.SWIM_CONFIG = {
     url:     "https://abcd1234.supabase.co",     // ← your Project URL
     anonKey: "eyJhbGciOi...long...key"            // ← your anon/public key
   };
   ```
   (Safe to commit/host — the anon key is meant for the browser; the database rules do the protecting.)

## 3. Create the coach logins

1. In Supabase: **Authentication** → **Users** → **Add user** → **Create new user**.
2. Enter the coach's email + a password, tick **Auto Confirm User**, create. Repeat for the second coach.
   - That's it — no email setup needed. They'll log in with that email + password in the app.
   - (When a coach logs in the first time, the app asks them for a display name — that's the name shown next to skills they tick off.)

## 4. Put it online (GitHub Pages)

Same as the coaches tracker — **but this time make sure the files land at the root of the repo, not inside a folder.**

1. **github.com/new** → name it e.g. `swimmers-progress` → **Public** → Create.
2. On the repo page → **Add file → Upload files**. In Finder, open *this* folder, select **all the files inside it**
   (`index.html`, `config.js`, `sw.js`, `manifest.webmanifest`, the three `.png` icons, and `supabase-schema.sql`)
   and drag **those files** onto the page — not the folder. Commit.
   - You can skip `SETUP.md` if you want, or upload it too — doesn't matter.
3. Repo **Settings → Pages** → Source: **Deploy from a branch**, branch **main**, folder **/ (root)** → Save.
4. Wait ~1 minute → the page shows your URL: `https://YOUR-USERNAME.github.io/swimmers-progress/`.
5. Open that URL. You should see the dashboard with the swim levels. Click **Coach log in**, sign in, set your name.

## 5. Install on the coaches' phones

Each coach: open the URL in their browser → **Add to Home Screen** (in Edge: the **•••** menu → Share → Add to Home Screen; in Safari: the Share button → Add to Home Screen). Tap the icon from then on.

## 6. Fix the checklists

The levels and skills are a first draft pulled from winandswim.nl. Log in as a coach → on the
swimmers list tap **Levels & skills** → rename / reorder / add / delete to match how you actually
assess. Changes apply for everyone immediately.

---

### Updating the app later
Edit the file(s) → re-upload to GitHub → **bump the version number in `sw.js`** (`swimmers-progress-v1` → `v2`)
so phones pick up the new version instead of the cached one.

### Notes
- Free Supabase projects pause after **7 days with zero activity** — with weekly lessons it stays awake;
  if it ever pauses, open the Supabase dashboard and click to resume (one click).
- Everything is stored in Supabase, not in the browser — clearing browser data won't lose anything.
- The app requires an internet connection to load and save (the data is in the cloud).
