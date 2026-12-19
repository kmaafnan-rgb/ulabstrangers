# ULAB Strangers: setup

1. supabase.com > New project (free).
2. SQL Editor > paste supabase-setup.sql > Run.
3. Authentication > Providers > Email: on. Authentication > Email Templates > Magic Link / Confirm signup: add {{ .Token }} so the email shows the 6-digit code.
4. Project Settings > API: copy Project URL and anon public key into index.html (top of the script).
5. Upload this folder to a GitHub repo > vercel.com > Add New Project > import it > Deploy. You get yourname.vercel.app.
6. Authentication > URL Configuration: set Site URL to your vercel.app link.

Moderation: in Supabase Table Editor, open `reports`, find the message_id, then look up the writer in `message_authors`.
