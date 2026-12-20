# Farmer’s Pride International (FPI)

Independent mobile-first agriculture and market-access platform for Farmer’s Pride International in Botswana.

## Included in this repository
- Public FPI app: \`index.html\` — home, moringa learning, product showcase, workshops, farmer information and enquiries.
- Team dashboard: \`admin.html\` — Supabase sign-in, admin/staff permissions, farmer and enquiry records, search, status changes and CSV export.
- Database: \`supabase-schema.sql\` and \`supabase-stage2.sql\`.
- Public client settings: \`config.js\` — Supabase URL and anon/public key placeholders only.
- Installable PWA shell: manifest, service worker and SVG icon.
- Android packaging foundation: Capacitor configuration, npm scripts and web asset build script.

## Important: not yet production-ready
The enquiry forms now submit to the Supabase \`enquiries\` table when configured. They do not work until the database migrations are run and \`config.js\` contains the correct project URL and anon/public key. A successful form submission means the record was saved; email or WhatsApp notifications are not configured.

The product catalogue, workshop dates, prices, stock, payment choices and batch example are illustrative. Checkout is not connected and must not be used to collect payments. FPI must verify product data, operational details, claims, image rights and its privacy policy before public launch.

## Publish the PWA with GitHub Pages
1. Open repository **Settings → Pages**.
2. Under Build and deployment, select **Deploy from a branch**.
3. Select branch **main** and folder **/(root)**, then save.
4. Wait until GitHub Pages confirms the published HTTPS URL.
5. Open that URL in Android Chrome and use **Install app** from the browser menu.

Do not assume the site is live until the Pages settings show a successful deployment.

## Configure Supabase
1. Create a Supabase project.
2. Run \`supabase-schema.sql\` in the Supabase SQL Editor.
3. Run \`supabase-stage2.sql\` after the first schema succeeds.
4. In Supabase Authentication, create the authorised team accounts. Disable public sign-ups for the team portal.
5. Copy each team member's Auth user UUID and assign a role in the SQL Editor:
   \`\`\`sql
   insert into public.user_roles(user_id, role) values ('AUTH-USER-UUID','admin');
   insert into public.user_roles(user_id, role) values ('AUTH-USER-UUID','staff');
   \`\`\`
   Run only the appropriate statement for each user; do not assign both roles unless intended.
6. Put the Supabase project URL and anon/public key into \`config.js\`.
7. Never put a Supabase \`service_role\` key in browser code, GitHub Pages, or the Android app.
8. Test both forms, sign-in, staff status updates and admin-only deletion with separate test accounts before launch.

## Android build foundation
This repository includes Capacitor scaffolding and a GitHub Actions cloud build workflow. To build an installable **debug APK** without setting up Android Studio on your phone, open the repository’s **Actions** tab, select **Build FPI Android APK**, choose **Run workflow**, and wait for the job to finish. Open the completed run and download the **FPI-Android-debug-APK** artifact. Extract the ZIP and install the APK on your Android device. Android may ask you to allow installation from that file source.

The workflow produces a debug-signed test APK, not a Play Store release. Do not distribute it as a production release. A signed release APK/AAB needs a private signing key and a separate protected release process.

For a local build, use a computer with a supported Node.js version, npm and Android Studio/Android SDK installed:

\`\`\`bash
npm install
npm run build
npm run android:add
npm run android:sync
npm run android:open
\`\`\`

Then build and sign the Android app in Android Studio. A release APK/AAB and signing key have **not** been generated here. The cloud workflow must still be run successfully to produce the debug APK. Keep the signing key private and backed up. Test the signed build on a real Android device before distribution.

The \`npm run build\` script copies the current public app, admin page, configuration and PWA assets into \`www/\` for Capacitor. The generated \`www/\` directory is intentionally ignored by Git.

## Security and launch checks
- The database role policies are intended to keep staff from deleting records or editing unrestricted fields; admins have broader access.
- The admin portal uses Supabase Auth. Use unique staff accounts and strong passwords.
- The dashboard currently loads up to 500 rows per table; pagination and audit logging are future hardening work.
- Add spam protection/rate limiting and configure notification delivery before launch.
- Publish an FPI-approved full privacy policy and confirm retention/deletion procedures.
- No software can be guaranteed “hack-proof”; security requires testing, monitoring and maintenance.

## Current delivery status
The source changes are committed to GitHub. The live Supabase project, production data, public Pages deployment, final app signing and actual Android APK/AAB still require setup and testing.
