# FPI administrator access

The administration portal is a separate page from the public FPI shop:

- Open `/admin.html` on the same deployed FPI website.
- Sign in with the email and password for an account that has the `admin` or `staff` role in Supabase Auth.
- Public sign-up must remain disabled for administrator accounts.

## Existing administrator

The connected FPI Supabase project currently has two accounts assigned the `admin` role in `public.user_roles`. Verify the intended account emails under Supabase Dashboard → Authentication → Users before launch. Do not assume a role count proves that a particular person has access. If its password is unknown, use **Forgot password?** on the admin sign-in page. Supabase sends the reset email to the account address.

For password recovery to return to the app, configure the deployed FPI URL in Supabase Dashboard → Authentication → URL Configuration → Redirect URLs. Keep the Site URL set to the deployed FPI site. Do not add wildcard redirects.

## Create another administrator

1. In Supabase Dashboard → Authentication → Users, create the new user with the intended email address and a temporary password. Confirm the email as required by your security policy.
2. Copy that user's Auth user UUID.
3. Open SQL Editor and run the statement below, replacing the placeholder with the copied UUID:

```sql
insert into public.user_roles (user_id, role)
values ('AUTH-USER-UUID-HERE', 'admin')
on conflict (user_id) do update set role = excluded.role;
```

For a non-admin team member, use `'staff'` instead of `'admin'`.

## Permissions

- **Admin:** view and search farmer registrations and enquiries, update statuses, export CSV, and delete records.
- **Staff:** view and search records, update statuses, and export CSV; cannot delete records or change roles.
- **Public visitors:** can submit permitted registrations and enquiries only.

Role changes must be made by an authorised project owner in Supabase SQL Editor. The browser app never creates or elevates roles. Never place a Supabase service-role key in `config.js`, the APK, or any browser code.

## Troubleshooting

- “Admin portal is not configured”: verify `config.js` has the correct Supabase project URL and public anon/publishable key.
- “No FPI staff permission”: the signed-in Auth user has no matching row in `public.user_roles`; add the role using the SQL above.
- Records fail to load or update: confirm all FPI migrations are applied and the signed-in account has the intended role.
- Password reset email does not arrive: check spam, Supabase Auth email settings, and the redirect URL allowlist.

## Password recovery email template

In Supabase Dashboard → Authentication → Email Templates → Reset Password, use a link that sends the one-time token hash to the admin page:

```html
<a href="{{ .SiteURL }}/admin.html?token_hash={{ .TokenHash }}&type=recovery">
  Reset your FPI administrator password
</a>
```

Then, in Authentication → URL Configuration:

1. Set **Site URL** to the exact deployed FPI website origin.
2. Add the exact deployed admin page URL (for example, `https://your-real-domain.example/admin.html`) to **Redirect URLs**. Replace the example with the real address; do not add a wildcard.
3. Save the settings and send a fresh reset email to test. Old links may have expired or point to the previous template.

The admin page accepts both this token-hash link and Supabase's standard recovery callback. After verification, it shows the new-password form and updates the signed-in administrator's password. The Supabase dashboard settings and a real email round-trip must still be completed and tested before calling recovery production-verified.
