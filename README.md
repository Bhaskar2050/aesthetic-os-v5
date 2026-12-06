# AESTHETIC OS V5.1: deployment guide (Android-only)

## Files
New: `supabase-config.js` (the ONLY place the Supabase URL + publishable key live).
Modified: `index.html` (reads config, login screen on open, Cloud Setup removed, developer diagnostics added, "Sync failed" label, v5.1.0), `sw.js` (caches the config file, cache v2), `README.md`.
Unchanged: `schema.sql`, `manifest.webmanifest`, icons.

## Supabase (one-time, your project ewvkysvtbcjpcqogsumw)
1. Dashboard → SQL Editor → run `schema.sql` (skip if you already ran it; it is unchanged).
2. Authentication → URL Configuration: Site URL = your GitHub Pages address (e.g. `https://NAME.github.io/REPO/`); add the same address under Redirect URLs. Password reset needs this.
3. Authentication → Providers → Email: keep "Confirm email" on, or turn it off for instant sign-up.
4. Never paste a secret/service_role key anywhere. Only the publishable key is in the app.

## Upload to GitHub from your phone
1. Open github.com in Chrome (use "Desktop site" if buttons are hidden) and sign in.
2. Open your repository → **Add file → Upload files**.
3. Select ALL files from the unzipped folder: `index.html`, `supabase-config.js`, `sw.js`, `manifest.webmanifest`, `icon-192.png`, `icon-512.png`, `schema.sql`, `README.md` (same names overwrite the old ones).
4. **Commit changes**. Then Settings → Pages → Deploy from branch `main` / root. Wait ~1 minute.
5. Open the Pages address in Chrome. If you still see the old version, close and reopen the app once (the offline cache updates in the background).
6. Install: Chrome ⋮ → Install app / Add to Home screen.

## Use
New phone → open app → log in (or Create account) → cloud data downloads automatically into the phone. If the phone already holds local records you are asked once whether to merge them (nothing is deleted; newest version of each record wins). "Continue without an account" keeps everything local-only. Sync runs on open, after changes, when internet returns, and via SYNC NOW. Status shown: Synced / Syncing / Offline / Sync failed. "Synced" appears only after the server answers successfully.

## Testing checklist (run on your phones)
1 Create account · 2 Log in · 3 Close/reopen, still logged in · 4 Log out shows login screen · 5 Reset password email → link → set new password · 6 Add workout/food/water/sleep → status Synced → check rows in Supabase Table Editor `records` · 7 Airplane mode: add records, status Offline · 8 Turn internet on: pending count drops to 0 · 9 Second phone: log in, data appears, no duplicates · 10 Edit on phone 2, SYNC NOW on phone 1, edit appears · 11 Edit same record on both while offline, then sync: newer one kept, conflict toast · 12 Second test account cannot see the first account's data · 13 More → Data → Developer diagnostics → Test connection.

## Limitations
- Whole-record newest-wins conflicts; the older edit is discarded.
- No background sync; the app must be open.
- Free Supabase projects pause after about a week of inactivity.
- Signed-out data on a shared phone stays on that phone; use Clear all data before handing it over.
- Developer diagnostics shows only non-secret info.
