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
