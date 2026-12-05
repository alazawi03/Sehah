# Sehah

Personal Android nutrition and weight tracker based on OpenNutriTracker (GPL-3.0). Upstream attribution and license remain intact.

## AI
Open Settings → AI assistance. Choose OpenAI or tap Google Gemini to prefill Google's OpenAI-compatible URL and a model. Enter your own API key, confirm the disclosure, and use the connection probe; choose another available model if needed. No keys should be committed. AI meal suggestions require review; nutrition comes from food databases.

## Arabic
Arabic is enabled as a preview; untranslated strings fall back to English.

## Android
Use the full flavor. For development: create .env with SENTRY_DNS, SUPABASE_PROJECT_URL and SUPABASE_PROJECT_ANON_KEY, then run flutter pub get, dart run build_runner build --delete-conflicting-outputs, and flutter build apk --flavor full --debug. Supply your own configured food backend for backend-dependent search; no upstream credentials are bundled. Debug signing is not production signing.
