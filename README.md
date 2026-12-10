# YouTube Lost Archive

**A community-powered archive for deleted, private, and unavailable YouTube videos.**

Public website: https://youtube-lost-archive.vercel.app/

YouTube Lost Archive helps preserve information about videos that are no longer available on YouTube. Community members can submit records, while administrators review each submission, improve its metadata, add a custom thumbnail, and decide whether it belongs in the public archive.

> **Editorial rule:** Community submissions are never published automatically. Every submission must be reviewed by an administrator before it appears in the public catalog.

## Features

### Public archive
- Browse approved video records.
- Search by video title, channel, description, category, or YouTube video ID.
- Filter records by reported availability, including deleted, private, and unavailable.
- Open an individual video record to view its available metadata.
- Follow the original YouTube link or check the related Wayback Machine page.
- View a custom thumbnail when one has been supplied; otherwise, the site can fall back to YouTube's thumbnail endpoint.

### Community contributions
- Submit a YouTube video URL and information about a missing video.
- Submissions enter the administrator review queue.
- Contributors may provide information and, where the submission form supports it, a thumbnail.
- Duplicate video IDs are rejected by the database.
- A submission is not visible in the public archive until an administrator approves it.

### Administrator tools
- Sign in through Supabase Authentication.
- Review pending submissions and approve or reject them.
- Edit existing archive records.
- Correct the title, channel, reported availability, category, description, and archive URL.
- Add a custom thumbnail by pasting a direct HTTPS image URL or uploading an image from a computer.
- Uploaded thumbnails are stored in the Supabase Storage bucket `video-thumbnails`.
- Supported uploaded image formats: JPG, PNG, and WebP. Maximum file size: 5 MB.

## How the review workflow works

1. **Community submission:** A visitor submits a video and the information they have.
2. **Pending review:** The record is saved for administrator review; it is not published yet.
3. **Administrator review:** An administrator checks the submission and can correct or supplement its information.
4. **Thumbnail and metadata:** The administrator can add or replace the thumbnail and complete the record.
5. **Decision:** The administrator approves or rejects the submission.
6. **Public archive:** Only approved records are shown in the public catalog.

## Technology

- **Frontend:** HTML, CSS, and JavaScript.
- **Database and authentication:** Supabase (PostgreSQL, Supabase Auth, and Row Level Security).
- **Thumbnail storage:** Supabase Storage.
- **Hosting and deployment:** Vercel.
- **Source control:** GitHub.

## Repository contents

- `index.html` — the public website and browser-side application.
- `supabase-setup.sql` — initial database schema, policies, and supporting database setup for a new installation.
- `supabase-admin-edit-thumbnails.sql` — database and Storage migration for administrator editing and custom thumbnails.
- `README.md` — project documentation.

## Supabase configuration

The frontend uses the Supabase project URL and a publishable key.

In `index.html`, locate the configuration constants and make sure they contain the values for your own Supabase project:

```js
const SUPABASE_URL = "https://YOUR_PROJECT_REF.supabase.co";
const SUPABASE_ANON_KEY = "sb_publishable_YOUR_PUBLIC_KEY";
```

The publishable key is designed to be used by a browser application when Row Level Security (RLS) is correctly configured.

**Never put a Supabase `sb_secret_...` key, `service_role` key, database password, or administrator password in `index.html`, GitHub, or any other public frontend code.**

## Database setup

### Existing YouTube Lost Archive project

The production project already has its `videos` table, `thumbnail_url` column, and `video-thumbnails` Storage bucket. Updating this README does not require running SQL or changing the database.

Do not rerun the initial schema script on the existing production database as part of a documentation update.

### New Supabase installation

For a new project only:

1. Create a Supabase project.
2. Open **SQL Editor**.
3. Run `supabase-setup.sql`.
4. Run `supabase-admin-edit-thumbnails.sql` to enable the administrator editing and custom thumbnail features.
5. Configure the frontend with that project's URL and publishable key.
6. Confirm that the database RLS policies and Storage policies are active before inviting public contributions.

The thumbnail bucket is named `video-thumbnails`. Public visitors can view stored thumbnails; upload, update, and delete permissions must remain restricted to authorized administrators.

## Administrator account

1. In Supabase, open **Authentication → Users** and create the administrator account.
2. Ensure the matching row in `public.profiles` has the `admin` role.
3. Sign in through the website's **Admin** control.
4. Use the administrator panel to review submissions and manage archive records.

Keep the administrator account private. Do not share its password with contributors.

## Deploying with Vercel

The live site is hosted at:

https://youtube-lost-archive.vercel.app/

To deploy updates:

1. Commit the updated project files to the connected GitHub repository.
2. Vercel detects the new commit and starts a deployment.
3. Wait until the deployment status is **Ready**.
4. Open the production URL and test the public catalog, a video detail view, and the contribution flow.

For this static HTML project, use the **Other** framework preset. The site does not require a frontend build command. Ensure `index.html` is in the configured project root.

## Run locally

From the project folder, start a local static server:

```bash
py -m http.server 8000
```

Then open:

http://127.0.0.1:8000/

The local server is for development and testing. Visitors use the public Vercel URL; they do not need your localhost address, PowerShell command, or Supabase project ID.

## Important notes and limitations

- The project archives video records and related information; it does not download or rehost YouTube videos.
- A Wayback Machine page capture does not guarantee that the video file or its thumbnail was archived.
- A YouTube thumbnail may no longer be available after a video is removed. An administrator can upload a preserved image to Supabase Storage.
- Reported availability (deleted, private, or unavailable) is community-supplied information unless independently verified.
- A record's presence in the archive is not proof of the reason it disappeared.
- Before scaling up public submissions, consider adding CAPTCHA/Turnstile, server-side rate limiting, a report/takedown process, backups, and a privacy policy.
- Respect copyright, privacy, and applicable platform terms when submitting or displaying material.

## Project principle

**The community helps recover the history. Administrators verify, enrich, and curate the archive.**
