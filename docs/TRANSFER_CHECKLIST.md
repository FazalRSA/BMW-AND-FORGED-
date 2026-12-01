# Moving the configurator to another account

A step-by-step checklist for moving the **database** (Supabase) and the **hosting** (Vercel) to a new owner, with the
website staying up the whole time.

> **Never put passwords, keys or customer data in this file or anywhere in this repository. It is public.**
> The backup (below) contains customer details and must be kept private.

**Who does what:** `[Old owner]` is the account that holds the projects today. `[New owner]` is the account receiving
them. `[Claude]` is anything Claude Code can prepare or check for you.

```mermaid
flowchart LR
    A["1. Prepare<br/>backup, accounts,<br/>fix two gaps"] --> B["2. Move the<br/>database<br/>(Supabase)"]
    B --> C["3. Check<br/>the live site"]
    C --> D["4. Move the<br/>hosting<br/>(Vercel)"]
    D --> E["5. Check again"]
    E --> F["6. Move the<br/>rest: emails,<br/>code, sign-in"]
    F --> G["7. Clean up<br/>and rotate keys"]
```

Expect **no downtime**. The only brief window is when a custom domain is switched over.

---

## 1. Prepare

### Backup
- [x] `[Claude]` Full backup of the database taken on 1 December 2026: all 16 tables (row counts checked against the live
  database), the stored images, the live structure (security policies, functions, triggers) and a copy of the migrations.
  It is a zip file, delivered privately, with its own `README-BACKUP.md`.
- [ ] `[Old owner]` Save that zip somewhere private (not the repository). It holds customer names, emails and phone numbers.
- [ ] `[Old owner]` Within a day of the move, ask Claude for a **fresh backup**, so nothing entered since is lost.

### Accounts
- [ ] `[New owner]` Create a **Supabase organization** and a **Vercel team** on the plan you want to pay for.
- [ ] `[New owner]` Add the old owner as a **member** of the new Supabase organization. Supabase requires the person doing
  the transfer to belong to both organizations ([Supabase docs](https://supabase.com/docs/guides/platform/project-transfer)).
- [ ] `[New owner]` Add the old owner to the new Vercel team as well.
- [ ] `[Old owner]` Confirm you are an **Owner** (not just an admin) of the current Supabase organization.
- [ ] `[Both]` Check the new plan covers the project's size and add-ons. Moving to a free plan removes paid add-ons.
- [ ] `[Both]` Check there is **no overdue invoice** and **no GitHub connection** on the Supabase project, as either blocks the
  Transfer button.

### Two gaps to close first (found while taking the backup)
- [ ] `[Claude]` **The enquiry form has no per-email limit.** `supabase/migrations/20261001090000_lead_hardening.sql` was
  never applied. Do **not** apply the file as written: it would replace the current `notify_lead_webhook` function with an
  older version and could break the emails. Apply only its two indexes and the rate-limit trigger, after a review.
- [ ] `[Claude]` **Three changes on the live database have no migration file:** `m2_m3_models`, `wheel_rim_sprites` and
  `wheels_website_rim_models`. Write them into `supabase/migrations/` from the live structure, so the repository can rebuild
  the database if it is ever needed.

### Freeze
- [ ] `[Both]` Agree a quiet hour: no catalogue edits in `/admin` and no deploys while the database moves.

---

## 2. Move the database (Supabase)

- [ ] `[Old owner]` Supabase → the project **Apex Forged Configurator** → Settings → General → **Transfer project** → choose
  the new organization. The organization also holds three unrelated projects, so transfer **only this one**, never the
  organization.
- [ ] `[Old owner]` Wait for the checks to pass, then confirm. A transfer cannot be undone directly, only transferred again.
- [ ] `[New owner]` Open the project in the new organization and confirm it shows as healthy.

What stays the same: the data, the web address, the keys, the stored files, the login accounts and the saved secrets
(Supabase docs). **No code change is needed.**

## 3. Check the live site

- [ ] The site loads and shows all 18 cars and 6 wheels with the right prices.
- [ ] `[Claude]` Run a headless browser check on the live site: a car turns when dragged, and a rim uploaded in `/admin`
  shows on the car. The check blocks all database writes, so no enquiry is created.
- [ ] Sign in at `/admin` and open each tab (Cars, Wheels, Finishes, Paints, Enquiries, Dealers, Sales).
- [ ] Sign in with Google and open the garage. A saved build still opens from its share code.
- [ ] Send **one real test enquiry** and confirm the email arrives. Then delete that test row in `/admin` → Enquiries.

---

## 4. Move the hosting (Vercel)

- [ ] `[Old owner]` Vercel → project **forged-configurator** → Settings → General → **Transfer Project** → choose the new team
  ([Vercel docs](https://vercel.com/docs/projects/transferring-projects)).
- [ ] `[New owner]` Confirm the deployments, domains and settings arrived. Integrations do not move: add any back.
- [ ] `[New owner]` Usage counters start again from zero. This is expected.
- [ ] `[New owner]` Re-check each custom domain. A root domain stays with its original owner unless it is moved too. A
  subdomain moves with the project.
- [ ] `[New owner]` Check the live web address still answers. If it changed, add the new address in two places: Supabase →
  Authentication → Redirect URLs, and the Google sign-in settings.
- [ ] Optional: link the project to the GitHub repository, so every merge deploys automatically. Today a merge deploys
  nothing and deploys are done by hand. Linking changes how releases work, so decide this on purpose.

## 5. Check again

- [ ] Repeat everything in section 3 on the live site.
- [ ] Deploy once from the new team and confirm the live site updates.

---

## 6. Move the rest

| Piece | What to do |
|---|---|
| **Emails** (n8n) | Export the "FORGEDSA · Mailer" and "Lead email" workflows and import them into the new n8n. Add the sender mailbox login again, then update the stored address in the database: `select vault.update_secret(id, '<new address>') from vault.secrets where name = 'lead_webhook_url'`. Send a test. |
| **Code** (GitHub) | Transfer the repository `FazalRSA/BMW-AND-FORGED-`, or add the new owner as an admin. An older copy exists at `Novahavens/BMW-AND-FORGED-`: decide which is the home and archive the other. |
| **Google sign-in** | In Google Cloud, open the sign-in client, add the new redirect addresses and, if the client itself moves, create it under the new owner and update it in Supabase → Authentication → Providers. |
| **Domain and DNS** | Moves with the registrar. Lower the DNS TTL a day ahead, and keep the old records until the new ones answer. |
| **Render preview** | An old preview site (`forgedsa-configurator.onrender.com`) builds from a branch that no longer matters. Delete it unless you still use it. |
| **3D model permission** | The cars are Blendkit models used with the author's written permission, given to the old owner. Ask him to confirm it covers the new owner, and file the reply next to `public/models/CREDITS.md`. |

## 7. Clean up

- [ ] `[New owner]` Rotate every secret the old owner could see: the stored webhook address, the wheel-ingest key
  (`ingest_keys`), the Supabase database password and any Vercel tokens.
- [ ] `[New owner]` Add your own admin address with `insert into public.admin_users (email) values ('...')`, then remove the
  old one. Do the same for dealers if needed.
- [ ] `[Old owner]` Remove yourself from the new accounts, and remove anything left behind in the old ones.
- [ ] `[Claude]` Update `README.md` and `docs/HANDOVER.md` with the new account names, and remove the old project and team
  identifiers from the docs.
- [ ] `[Both]` Keep the backup for 90 days, then delete it.

---

## If something goes wrong

| Problem | What to do |
|---|---|
| The site shows no cars after the database move | Check the project is healthy in the new organization. The site falls back to the built-in catalogue, so it should still show cars. |
| Sign-in fails | The web address is missing from Supabase → Authentication → Redirect URLs, or from the Google client. |
| No enquiry emails | The stored webhook address, or the mailbox login in n8n, was not re-created. Enquiries are still saved and listed in `/admin`. |
| A transfer went to the wrong place | Transfer it again to the right one. Neither transfer can be undone in a single click, and the backup is the safety net. |
| The database is lost or corrupted | Follow "Restoring" in the backup's `README-BACKUP.md`. |

---

## Rebuilding instead of transferring

Only do this if the new owner cannot join the old organization. It means a new web address and key, which are written into
`services/supabaseClient.ts` and `.env.example`, and everyone is signed out. You would apply the migrations plus the three
live-only changes above, create the login accounts, restore the data and the stored files, re-create the secrets, redeploy
the `ingest-wheel` function, and then deploy the app with the new address. Details:
[Supabase: migrating auth users](https://supabase.com/docs/guides/troubleshooting/migrating-auth-users-between-projects).
