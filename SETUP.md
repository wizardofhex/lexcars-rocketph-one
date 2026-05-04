# Lex's Used Car Dashboard — Deploy Guide

Static dashboard hosted on Vercel at **lexcars.rocketph.one**, refreshed daily by a scheduled task on Bill's PC that pushes to GitHub.

---

## Architecture

```
[Bill's PC, 7 AM daily]
    Scheduled task fetches fresh listings via Claude in Chrome
    -> writes new index.html
    -> git add + commit + push
                |
                v
         [GitHub repo]
                |
                v (auto-deploy webhook)
                |
            [Vercel]
                |
                v
       lexcars.rocketph.one
```

Why this architecture: Vercel can't fetch from CarGurus/AutoTrader/TrueCar from a server-side cron — bot protection blocks data-center IPs. Bill's local Chrome session works because it looks like normal human browsing. So local fetch + cloud host is the only path that stays reliable.

---

## One-time setup

### 1. Move this folder to a permanent home

Move the entire `lexcars-site/` directory out of the Cowork outputs folder (which gets cleared between sessions). A good spot:

```
C:\Users\billb\Projects\lexcars-rocketph-one\
```

After moving, this is your "deploy directory."

### 2. Create the GitHub repo

```powershell
cd C:\Users\billb\Projects\lexcars-rocketph-one
git init
git add .
git commit -m "Initial commit"
gh repo create lexcars-rocketph-one --public --source=. --push
```

(Or create the repo on github.com first, then `git remote add origin ...` and `git push -u origin main`.)

### 3. Connect to Vercel

```powershell
cd C:\Users\billb\Projects\lexcars-rocketph-one
vercel link
```

Follow prompts:
- Set up and deploy? **Y**
- Scope? **Your account**
- Link to existing project? **N**
- Project name? **lexcars-rocketph-one** (or whatever you prefer)
- Directory? **./** (default)

Then:
```powershell
vercel --prod
```

Vercel gives you a URL like `lexcars-rocketph-one.vercel.app` — confirm the page loads.

### 4. Add custom domain in Vercel

In Vercel dashboard → Project → Settings → Domains:
- Add `lexcars.rocketph.one`
- Vercel shows you the CNAME target, typically `cname.vercel-dns.com`

### 5. Add the CNAME at your DNS provider

For `rocketph.one`:
- **Type:** CNAME
- **Name:** `lexcars`
- **Value:** `cname.vercel-dns.com` (whatever Vercel shows you)
- **TTL:** 300 (5 min) for fast initial propagation; bump up later if you want

DNS propagates in 5–60 minutes. Vercel auto-issues an SSL cert.

### 6. Confirm in browser

Visit `https://lexcars.rocketph.one` — you should see the dashboard. Done.

---

## Daily refresh

The scheduled task `refresh-used-car-dashboard` already runs at 7 AM. After this setup, it'll be updated to also do:

```powershell
cd C:\Users\billb\Projects\lexcars-rocketph-one
git pull --rebase
copy <fresh index.html> ./index.html
git add index.html
git commit -m "Daily refresh: <date>"
git push origin main
```

Vercel sees the push, redeploys in ~30 seconds, lexcars.rocketph.one shows fresh data.

---

## Troubleshooting

**Page says "Refreshed [old date]"** — The scheduled task didn't push. Check the task's last run in Cowork's Scheduled section. Common causes: Chrome browser disconnected, GitHub credentials expired, sites bot-blocked everything.

**Some site has 0 listings** — Bot protection blocked that fetch on the morning run. The task preserves the previous day's data for that site, so it should still show the old listings. If it doesn't, the JSON parse logic broke — let me know.

**View Listing links go to a search page instead of the listing** — The site changed its DOM. Tell me which site/listing and I'll re-probe and fix the parser.

**Want to update something manually?** Edit `index.html`, `git commit -am "..."`, `git push`. Vercel redeploys automatically.
