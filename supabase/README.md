# Server part

The database schema is already in the Supabase project. These steps add the
Edge Functions.

1. SQL Editor: run `migrations/20261228000000_sign_in_attempts.sql`.
2. In the project folder:

   ```
   npx supabase login
   npx supabase functions deploy --project-ref uczhfhdnrrwckpieqlpm --use-api
   ```

3. Dashboard, Edge Functions, Secrets: add `GEMINI_API_KEY` (from Google AI
   Studio). `GEMINI_MODEL` is optional; the default is `gemini-helium`.
4. Dashboard, Authentication, URL Configuration, Redirect URLs: add
   `lv.mytrainer.mytrainer://login`.
5. Optional, Google sign-in: Authentication, Sign In / Providers, Google. The
   button appears in the app once the provider is on.

Without step 2 the app still signs in, but doesn't count failed attempts; the
barcode search uses only the app's own database and food photos are unavailable.

Tests: `node --experimental-strip-types --test supabase/tests/shared.test.ts`
