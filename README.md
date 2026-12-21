# Farmer’s Pride International (FPI)

Independent mobile-first agriculture and market-access platform for Farmer’s Pride International in Botswana.

## Current project status — 21 December 2026

- The FPI source is maintained on the `main` branch.
- Supabase project `czwehaziejboifgprtam` is connected in `config.js` using the public anon key.
- Database migrations 1–4 have been applied: initial schema, role permissions, public enquiry security, and public farmer-registration hardening.
- Tables: `farmers`, `enquiries`, `admins`, and `user_roles`; row-level security is enabled.
- No FPI admin or staff account has been provisioned yet.
- The Android GitHub Actions workflow builds and verifies a debug APK. A successful phone installation still needs a real-device test.
- Product prices, stock and workshop dates remain illustrative. Checkout records customer order requests, but payment instructions must be configured by an administrator and transfers are manually verified. No payment gateway is connected.

## Main files

- `index.html` — public FPI app, learning content, product showcase, farmer hub and enquiry forms.
- `admin.html` — Supabase-authenticated admin/staff dashboard, including administrator-only payment method configuration.
- Customer accounts use Supabase Auth sign-up, sign-in and password recovery. Checkout order requests are stored in the FPI enquiries dashboard; payment is still manually confirmed by FPI.
- The in-app assistant is branded Sadi. At present it uses the local FPI knowledge base, not the separate enterprise SADI AI backend; live AI requires a protected server-side integration.
- `config.js` — Supabase project URL and public anon key only.
- `supabase-schema.sql`, `supabase-stage2.sql`, `supabase-stage3.sql`, `supabase-stage4.sql`, `supabase-stage5.sql`, `supabase-stage6.sql`, `supabase-stage7.sql` — database migrations. Stage 5 creates administrator-managed payment instructions and Stage 6 separates admin insert/update policies for Orange Money, MyZaka, Smega, BTC and local bank transfer.
- `.github/workflows/android-debug.yml` — Android debug build and verification.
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
- Configure spam protection, notifications, privacy policy and data-retention procedures.
- Test the APK on the target Android phones.
