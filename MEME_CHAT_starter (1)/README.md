# MEME CHAT — starter app

This is a real React web-app starter. It includes the interface and Supabase wiring for accounts, profiles, channels, persistent messages, friend requests and invite tokens. The meme-year gallery and MemeBot are demo features in this starter.

## What is live vs. demo right now?
- **Online backend:** enabled after you create a Supabase project, run `supabase/schema.sql`, and add your project URL + anon key to `.env`.
- **Accounts and profiles:** Supabase email/password authentication and username/avatar URL profile fields.
- **Channels and messages:** database-backed message history and realtime updates.
- **Friends:** username lookup and friend-request creation. Accept/decline screens are not yet implemented.
- **Private invitations:** token generation is wired to the database, but invite redemption and access enforcement must be completed before treating invite links as secure.
- **MemeBot:** local demo replies, not a connected AI model yet.
- **Memes:** original sample captions for each year, not a licensed archive of internet images.

## 1. Create the backend
1. Create a project at https://supabase.com/ (ask a parent/guardian to help with accounts and billing settings if needed).
2. In the Supabase dashboard, open **SQL Editor**, paste and run `supabase/schema.sql`.
3. Open **Project Settings → API** and copy the Project URL and anon/public key.
4. Copy `.env.example` to `.env` and fill in the values. Never put a `service_role` key in the browser or share it.

## 2. Run the app
Install Node.js, then in this folder run:

```bash
npm install
npm run dev
```

Vite prints a local preview URL.

## 3. Publish online
1. Push this folder to a private GitHub repository.
2. Import the repository into https://vercel.com/.
3. In Vercel → Project Settings → Environment Variables, add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`.
4. Deploy. Vercel will provide a public HTTPS URL.
5. In Supabase Authentication → URL Configuration, add your deployed URL to Site URL and Redirect URLs.

## Security work required before sharing publicly
This starter is not production-hardened. The included policies are a baseline for a prototype: messages currently have a simple room identifier and broad signed-in read access. Before inviting other people, implement room membership checks, invite redemption with expiry and single-use rules, abuse/report/block controls, rate limits, and stronger validation. Keep invite links private. Do not collect sensitive personal information.

## Important
I cannot publish this into your Supabase/Vercel accounts from this chat or create a live public URL without access to those accounts. This package gives you the source and setup instructions; the app is not online until the steps above are completed.
