# Farmer’s Pride International (FPI)

Independent mobile-first agriculture and market-access platform for Farmer’s Pride International in Botswana.

## Current project status — 22 December 2026

- The FPI source is maintained on the `main` branch.
- Supabase project `czwehaziejboifgprtam` is connected in `config.js` using the public anon key.
- Supabase migration history currently contains stages 1–7. The Stage 8 content-studio tables and storage bucket are present in the database, but `supabase-stage8.sql` is not yet represented in migration history; reconcile this before relying on automated database resets or new environments.
- Tables: `farmers`, `enquiries`, `admins`, and `user_roles`; row-level security is enabled.
- Two accounts currently have the `admin` role in `public.user_roles`; verify the intended administrator identities in Supabase Authentication before launch.
- Android GitHub Actions builds and verifies APKs. The production workflow still falls back to a debug APK until all four upload-signing secrets are configured; a successful real-device installation test is still required.
- Current live data check: 0 published products, 0 published events, 0 published knowledge articles, 0 announcements and 0 enabled payment methods. Administrators must enter FPI-approved content before public sales. Administrators must enter FPI-approved content before launch. Checkout submits order requests to the FPI enquiries table; it does not collect or automatically verify payments. No payment gateway or Shopify checkout is connected.

## Main files

- `index.html` — public FPI app, learning content, product showcase, farmer hub and enquiry forms.
- `admin.html` — Supabase-authenticated admin/staff dashboard for farmer/enquiry operations, calendar, moringa articles, product/photo management, in-app announcements and administrator-only payment configuration. Creating/inviting admin accounts is still handled in Supabase, not from this portal. It is a separate installable Admin PWA (`/admin.html`, with `/admin/` as a shortcut) using its own `admin.webmanifest`; it shares the FPI Supabase backend and does not require a second installation for updates.
- Customer accounts use Supabase Auth sign-up, sign-in and password recovery. Checkout order requests are stored in the FPI enquiries dashboard; payment is still manually confirmed by FPI.
- The in-app assistant is branded Sadi. It currently uses local FPI guidance; a protected live AI backend is not connected to this app.
- `config.js` — Supabase project URL and public anon key only.
- `supabase-schema.sql` through `supabase-stage8.sql` — database schema and security changes. The connected database includes admin-managed products, events, moringa knowledge, in-app announcements and payment instructions.
- `.github/workflows/android-debug.yml` — Android debug build, static checks and emulator runtime verification.
- `.github/workflows/android-apk.yml` — signed Android release build when upload-signing secrets are configured; otherwise it produces a debug APK.
- The app and PWA reference the official FPI 2027 logo published on the official FPI website; Android workflows also download it for the native launcher icon.
- `capacitor.config.json`, `package.json`, `scripts/build-web.js` — Android/web build setup.
- `manifest.webmanifest`, `sw.js`, `icon.svg` — installable PWA assets.

## Provision the first FPI administrator

1. In the Supabase dashboard, open Authentication → Users and create the authorised user.
2. Copy the user's Auth UUID.
3. In SQL Editor, run the following, replacing the placeholder with that UUID:

```sql
insert into public.user_roles (user_id, role)
values ('AUTH-USER-UUID', 'admin');
```

For staff, use `'staff'` instead of `'admin'`. Do not enable public sign-ups for the admin portal. Never share passwords or put a service-role key in the app.

## Administrator login and access

See [ADMIN_ACCESS.md](ADMIN_ACCESS.md) for the admin portal URL, password recovery, role permissions, and secure instructions for provisioning additional administrators or staff.

## Android debug APK

Open the repository's Actions tab, run **Build and verify FPI Android APK**, then download the artifact from a successful workflow run. This is a debug build, not a Play Store release. Confirm installation on a real Android device before treating it as ready for use.

## Before public launch

- Confirm real products, prices, stock and workshop information.
- Connect and test an approved checkout/payment provider before accepting payments.
- Test farmer registration, public enquiries, admin login and staff permissions.
- Configure spam protection, external notifications (email/SMS/push), privacy policy and data-retention procedures. Current announcements are in-app only.
- Enable Supabase leaked-password protection and review the remaining database performance/security advisories.
- Confirm the official logo URL remains available from FPI’s website and test PWA installation/offline behaviour.
- Test the APK on the target Android phones.
