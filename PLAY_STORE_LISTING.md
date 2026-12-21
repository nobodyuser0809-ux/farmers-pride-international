# FPI Google Play Store listing draft

## App identity
- Store name: Farmer’s Pride International
- Android application ID: `bw.co.farmersprideinternational.app`
- Category: Business / Education (choose the closest available category in Play Console)
- Default language: English
- Suggested distribution: Free
- Play Store contact email: lebanggagoope@gmail.com
- Privacy policy: publish the standalone `privacy.html` page on the verified public FPI HTTPS website, then paste its final public URL into Play Console. Do not use a preview or branch URL.

## Short description
Moringa growing, farmer support, local weather and FPI product enquiries.

## Full description
Farmer’s Pride International (FPI) is a Botswana-focused platform for moringa farmers, customers and people interested in sustainable agriculture.

Use the FPI app to:
- Explore moringa growing and practical agricultural learning content.
- View FPI workshops and published calendar events.
- Check local weather forecasts, weather maps and field-oriented weather guidance.
- Browse products published by the FPI team.
- Send product, trade, training and farmer-support enquiries.
- Submit order requests and review payment instructions configured by FPI.
- Create an FPI account and manage your sign-in.
- Contact the FPI team for availability, delivery and further assistance.

Orders are requests for confirmation, not proof of payment. FPI currently displays administrator-configured payment instructions and manually confirms transfers. The app does not automatically process or verify mobile-money, bank or cryptocurrency payments.

Product availability, prices, workshop details and delivery arrangements are subject to confirmation by FPI.

## Store assets and declarations still required
- App icon at Play Console's required dimensions.
- Phone screenshots captured from the final production build.
- Feature graphic and any tablet screenshots required by Play Console.
- Verified public privacy-policy URL.
- App access instructions for reviewers if any feature requires sign-in.
- Accurate Data safety form based on actual Supabase, weather and Sadi data flows.
- Content rating questionnaire.
- Target audience and ads declarations.
- Developer account verification and Play App Signing acceptance.
- Closed testing if Play Console identifies the account as a new personal developer account subject to the 12-testers / 14-days requirement.

## Technical release gates
- Upload a signed Android App Bundle (.aab), not only an APK.
- Target Android 16 / API 36 for new-app submissions from 31 August 2026.
- Keep the persistent upload keystore and its passwords outside the repository.
- Configure GitHub Actions secrets: `FPI_UPLOAD_KEYSTORE_BASE64`, `FPI_UPLOAD_STORE_PASSWORD`, `FPI_UPLOAD_KEY_ALIAS`, and `FPI_UPLOAD_KEY_PASSWORD`.
- Complete CI, install, sign-in, password-recovery, catalogue, calendar, photo-upload and order-request tests before production rollout.
