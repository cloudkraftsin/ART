# StudioLedger — Vendor Production & Accounting Portal

A private multi-user portal for a studio and its vendors. Frontend assets are served by a Cloudflare Worker; Cloudflare D1 is the shared database. No Supabase or browser-only storage.

## Included in this starter
- Required email/ID + password login for Admin and every Vendor (no guest access).
- PBKDF2-SHA256 password hashes; passwords are never stored as plain text.
- Signed, HttpOnly session cookie; API checks the user against D1 on every request.
- Deactivating a vendor blocks login and invalidates existing sessions; password reset also invalidates old sessions.
- Server-enforced Admin/Vendor permissions and vendor-scoped statements/parcels.
- Separate vendor rate cards; historical production items retain saved prices.
- Production batches, manual price overrides/custom items, payments, statements and incoming parcels.
- Audit log, idempotency keys and A4 browser print-to-PDF.

## Stack
React + TypeScript + Vite · Cloudflare Workers · Cloudflare D1 · Web Crypto PBKDF2 + HMAC.

---

# Deployment — follow in order

## 1. Prerequisites
Install Node.js 20 LTS or newer and Git. Create a Cloudflare account and a GitHub account.

## 2. Create the GitHub repository
1. Download/extract this project.
2. Create a new **empty** GitHub repository (do not add a second README or licence).
3. Upload the contents of the `vendor-portal` folder to the repository root. `package.json`, `wrangler.toml`, `src/`, `worker/` and `migrations/` should be at the root.
4. Do not upload `.dev.vars`, real passwords, API secrets or generated credential SQL.

## 3. Install and log in
```bash
npm install
npx wrangler login
```

## 4. Create the D1 database
```bash
npx wrangler d1 create vendor-portal-db
```
Copy the returned `database_id` into `wrangler.toml`, replacing `REPLACE_WITH_YOUR_D1_DATABASE_ID`. Keep `database_name = "vendor-portal-db"`.

## 5. Apply database migrations
```bash
npm run db:migrate
```
This creates the users, vendors, rate cards, production, payment, parcel and audit tables in the **remote** D1 database. Run it once for a new database.

## 6. Set the session signing secret
Generate a long random secret (at least 32 random characters), then run:
```bash
npx wrangler secret put SESSION_SECRET
```
Paste the secret when prompted. Do not put it in GitHub, source code or `wrangler.toml`. If you lose/change it, all users will need to log in again.

## 7. Create the first Admin account
Run locally in the project folder:
```bash
npm run admin:create
```
Enter the Admin email (this is the Admin login ID), display name and a strong password of at least 12 characters. The script prints a SQL `INSERT` statement containing a salted PBKDF2 password hash — it does not print the plain password.

Open Cloudflare Dashboard → Workers & Pages → D1 → `vendor-portal-db` → Console. Paste and run the generated SQL. Do not paste the plain password into SQL. Only create one initial Admin this way. After that, create vendor accounts from Admin → Vendors.

## 8. Build and deploy
```bash
npm run build
npm run deploy
```
The Worker serves the Vite `dist` assets and `/api/*` endpoints from the same origin. Open the `*.workers.dev` URL shown by Wrangler. Sign in using the Admin email and password created in step 7.

## 9. Create vendors
1. Sign in as Admin.
2. Open Vendors → Add vendor.
3. Enter the vendor/studio name, unique login email (their login ID), and a strong temporary password (12+ characters).
4. Share those credentials privately with that vendor. Ask them to change the temporary password through a secure password-change workflow before broad use; this starter currently supports Admin-initiated password reset.
5. Add that vendor's rates under Rate Cards. Perfect Stroke/Perfect Strokes receives the supplied initial rate card automatically when created. Other vendors get their own rate cards entered by Admin.

## 10. Verify access before real data
- Open the portal in a private/incognito window and confirm it shows the login screen.
- Try an incorrect password; it must be rejected.
- Sign in as Admin; confirm Vendors and Rate Cards are visible.
- Create a test vendor and sign in as that vendor in another browser/device.
- Confirm the vendor cannot see Admin menus or create/edit production, rates or payments.
- Confirm vendor A cannot access vendor B's statement by changing URL parameters. The API should return 403 or scope the response to the signed-in vendor.
- Deactivate the test vendor in Admin; its next API request should be rejected and it should not be able to log in.
- Reactivate it and reset its password; old sessions should stop working.
- Enter test production, record a test payment, and print a statement using A4 / Save as PDF.
- Test with two or more devices before importing live accounting records.

## Perfect Stroke initial rates
| Size | Single | Double | Triple |
|---|---:|---:|---:|
| 15 cm | ₹100 | ₹150 | ₹200 |
| 20 cm | ₹150 | ₹250 | ₹400 |
| 25 cm | ₹200 | ₹300 | ₹450 |
| Only Portrait | — | — | ₹300 |

The Only Portrait entry is stored as a separate `portrait` rate. Existing production rows keep the rate snapshot saved when created; future production uses the latest rate card. If Perfect Stroke already existed before this version was deployed, add its rates manually in Admin → Rate Cards.

## Important limitations to know
- This is a starter implementation and must be tested in your Cloudflare account before production use.
- Login uses email as the ID. There is no guest login. Admin and every vendor have separate credentials.
- Admin can reset vendor passwords; a self-service vendor password-change screen is not included yet.
- A4 export currently uses the browser print dialog (choose paper size A4 and Save as PDF).
- Parcel tracking currently covers incoming parcels. Outgoing dispatch workflow, advanced analytics charts and formal tax-invoice numbering are not included yet.
- Take regular D1 backups. Test with sample data first and verify statements before settling real payments.

## Local development
```bash
npm run dev
```
For local API/database development, configure a local D1 database and local `SESSION_SECRET` in `.dev.vars`; do not commit `.dev.vars`. Production deployment uses the remote D1 database configured in `wrangler.toml`.
