# Proof.

**Plan it. Prove it.** / **วางแผน พิสูจน์ ทำได้จริง**

A mobile-first Flutter Web (PWA) life planner where tasks are completed by submitting proof — live photos, lenient Gemini AI verification, GPS check-ins, AI + location combo proofs, focus timers, or written reflections.

## Stack

- **App:** Flutter Web (PWA), Riverpod, go_router, Material 3 (light theme), English + Thai (`gen-l10n`)
- **Backend:** Supabase (Postgres + RLS, Auth via Email OTP, Private Storage, Edge Functions)
- **AI:** Google Gemini (server-side in `submit-proof` Edge Function)
- **Hosting:** Vercel (`build/web`), deployed via GitHub Actions

## Local development

1. Copy `env.example.json` to `env.json` and fill in your Supabase URL and publishable key (`sb_publishable_...`).
2. Install packages and generate localizations:
   ```bash
   flutter pub get
   flutter gen-l10n
   ```
3. Run the web app:
   ```bash
   flutter run -d chrome --dart-define-from-file=env.json
   ```

## Tests & build

```bash
flutter analyze
flutter test
flutter build web --release --dart-define-from-file=env.json
```

## Production setup checklist

1. **Gemini API key (Supabase Edge Function Secret):**
   - Get a key at https://aistudio.google.com/apikey
   - Supabase Dashboard → **Edge Functions → Secrets** → add `GEMINI_API_KEY` (and optionally `GEMINI_MODEL`, default `gemini-3.8-flash`).
2. **Email OTP template & SMTP (Supabase Auth):**
   - Set up custom SMTP (e.g., Resend with your domain) in Supabase → **Auth → SMTP Settings** so emails deliver to public users and unlock custom email templates.
   - Edit **Auth → Email Templates → Magic Link** to include `{{ .Token }}` (the numeric code users type inside the app).
3. **Vercel + GitHub Actions deployment:**
   - Push this repo to GitHub.
   - Create a Vercel project connected to your account.
   - Add GitHub repo secrets: `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`.
   - Every push to `main` builds `build/web` and deploys to Vercel.
4. **Support email:**
   - Update `Env.supportEmail` in `lib/core/config/env.dart` for the Privacy Policy and Terms pages.
