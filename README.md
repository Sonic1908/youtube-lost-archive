# YouTube Lost Archive — Community Edition

This is an English-language starter website for a community-powered lost-video archive.

## Included
- Responsive dark archive interface.
- Search by title, channel, description, category or YouTube ID.
- Filters for deleted, private and unavailable videos.
- YouTube thumbnails when still available.
- Original YouTube links and Wayback Machine archive links.
- Public contribution form (no visitor account required).
- Submissions enter a moderation queue.
- Admin sign-in and approve/reject interface using Supabase Auth.
- PostgreSQL database schema and Row Level Security policies.

## 1. Quick preview (demo mode)
1. Open `index.html` in a modern browser.
2. The page works in demo mode.
3. Contributions are stored only in that browser and are NOT shared with other visitors.

## 2. Enable real community submissions with Supabase
1. Create a project at https://supabase.com/.
2. In the Supabase Dashboard, open SQL Editor.
3. Run the complete contents of `supabase-setup.sql`.
4. Open Project Settings > API (or API Keys) and copy the Project URL and anon/public key.
5. Open `index.html` in a code editor.
6. Find these constants near the bottom of the file:

   ```js
   const SUPABASE_URL = "YOUR_SUPABASE_PROJECT_URL";
   const SUPABASE_ANON_KEY = "YOUR_SUPABASE_ANON_KEY";
   ```

7. Replace the placeholders with your own Supabase Project URL and anon/public key.
8. Save and deploy the website to a static host such as Vercel, Netlify or Cloudflare Pages.

The anon/public key is intended for browser use when Row Level Security is correctly configured. NEVER put a Supabase `service_role` key or secret key in this HTML file.

## 3. Create your administrator account
1. In Supabase, open Authentication > Users.
2. Add a user with your email and a strong password.
3. Copy the user's UUID.
4. In SQL Editor, run this command, replacing the email:

   ```sql
   update public.profiles
   set role = 'admin'
   where id = (
     select id from auth.users
     where email = 'YOUR_ADMIN_EMAIL'
   );
   ```

5. Open your website and use the **Admin** button to sign in.
6. Review pending submissions and approve or reject them.

Do not expose the admin password or share the admin account. The browser interface checks the admin profile, and the database enforces permissions through Row Level Security.

## 4. How community participation works
- Anyone can submit a YouTube URL and information about a missing video.
- The website extracts and validates the 11-character YouTube video ID.
- Duplicate video IDs are rejected by the database.
- New submissions are marked pending by a database trigger.
- Only approved records are visible in the public archive.
- Only an administrator can approve or reject submissions.

## 5. Important limitations and production checklist
- This starter does not download or host YouTube videos.
- A Wayback Machine page capture does not guarantee that the video file was archived.
- Thumbnail URLs may stop working if YouTube removes the thumbnail.
- The archive's status labels are community reports, not proof of why a video disappeared.
- Before a large public launch, add CAPTCHA/Turnstile, server-side rate limiting, a report/takedown process, backups and a privacy policy.
- Consider moving the Supabase connection and validation into a server-side API as the project grows.

## Run locally with Python
From this folder:

```bash
py -m http.server 8000
```

Then visit http://localhost:8000.


## Video detail information
Click a video's thumbnail, title or **View details** button in the public catalog to open its information panel. It displays the title, channel, video ID, reported availability, category, date added, contributor, community notes, original YouTube link and Wayback Machine link when supplied (or a Wayback search link).


## Admin editing and custom thumbnails
Run `supabase-admin-edit-thumbnails.sql` once in Supabase SQL Editor. This migration:
- Adds `thumbnail_url` to video records.
- Grants metadata editing to authenticated admins only (RLS still checks `profiles.role = 'admin'`).
- Creates the public-read `video-thumbnails` Storage bucket.
- Restricts thumbnail uploads, updates and deletes to archive admins.

After replacing `index.html`, re-enter your own Supabase Project URL and `sb_publishable_...` key in the two configuration constants. Do not use a `sb_secret_...` key in browser code.

In Admin > Manage archive records, select **Edit record**. You can paste a direct HTTPS thumbnail image URL or upload a JPG, PNG or WebP image up to 5 MB. The uploaded file is stored in Supabase Storage. The custom thumbnail is used in the public cards and video detail panel. If the custom thumbnail URL is blank, the site falls back to YouTube's thumbnail endpoint.
