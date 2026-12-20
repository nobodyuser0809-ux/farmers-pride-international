# Farmer’s Pride International (FPI)

Independent Botswana agricultural platform. The repository contains a mobile-first website and installable PWA shell.

## Current stage
- FPI information, moringa learning, farmer and customer enquiry sections.
- Product/market-access showcase; enquiries only, not a live inventory or checkout.
- PWA manifest, service worker and SVG app icon.
- Supabase schema prepared, but no live database credentials are configured.

## Not ready for commercial launch
Live payment/checkout, staff login and admin dashboard, live Supabase connection, email notifications, spam protection, verified stock/prices/photos and final business-contact checks remain outstanding. Do not accept payments or promise orders through this demo yet.

## Publish with GitHub Pages
1. Open repository Settings > Pages.
2. Under Build and deployment, choose Deploy from a branch.
3. Select branch main and folder /(root), then Save.
4. Wait for GitHub Pages to show the published URL. It should be https://nobodyuser0809-ux.github.io/farmers-pride-international/
5. Open the HTTPS site in Android Chrome and choose Install app from the browser menu.

## Supabase setup (before collecting submissions)
1. Create a Supabase project.
2. Run supabase-schema.sql in the Supabase SQL Editor.
3. Create a staff user and add that user's UUID to public.admins.
4. Add the Supabase project URL and anon public key to the CFG object in index.html.
5. Test farmer registration and enquiries. Never put a service_role key in browser code.

## Launch checks
Confirm official FPI phone numbers and email, product availability, prices, product photos and usage claims, shipping terms, regulatory statements and image permissions. No website is completely hack-proof; keep dependencies and access rules reviewed.


## Stage 2 administration (in progress)
- `admin.html` is the protected staff/admin portal (Supabase Auth).
- `config.js` contains placeholders for the Supabase project URL and anon/public key only.
- `supabase-stage2.sql` adds separate admin/staff roles, staff read access, status-only staff updates through database functions, and admin-only deletion/full edits.
- Run `supabase-schema.sql` first, then `supabase-stage2.sql`.
- Create team accounts in Supabase Authentication, then manually assign roles in the SQL Editor using the user's Auth UUID:
  `insert into public.user_roles(user_id, role) values ('AUTH-USER-UUID','admin');`
  or role `staff`. Do not let users register their own team accounts.
- Add the project URL and anon/public key to `config.js`. Never use the service_role key in browser or Android app code.
- Open `/admin.html` to sign in. Staff can search/filter, update statuses and export CSV. Only admins can delete records.
- The dashboard is not production-connected until the SQL migration has been run and the project configuration and accounts have been set up.

## App delivery
The current repository is an installable Progressive Web App (PWA) foundation. It can be installed from Android Chrome after HTTPS deployment. A signed Android APK/AAB still requires packaging and signing (for example with Capacitor and Android build tooling); that is a separate release step and is not created by GitHub Pages alone.
