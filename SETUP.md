# OUR.VISUAL – Supabase setup (about 10 minutes)

Files: `index.html` (your website, already connected to your Supabase project), `supabase-setup.sql` (database + storage + security) and this guide.

Your project: `https://tkleabcfjhthqrbxkrwu.supabase.co` (URL and publishable key are already inside `index.html`).

## 1. Database, storage and security (SQL Editor)
1. Open https://supabase.com/dashboard and select your project.
2. Left menu: **SQL Editor > New query**.
3. Paste the **whole** content of `supabase-setup.sql` and click **Run**. It should say "Success. No rows returned" (the last block may show one result row, that is fine).
   This creates: table `site_content` (all your text, projects, skills, experience), table `admins`, the public storage bucket `media`, and the security rules (everybody can read, only your admin can write).

## 2. Create your admin login (Authentication)
1. Left menu: **Authentication > Users > Add user > Create new user**.
2. Email: `nrenga82@gmail.com` (must match `ADMIN_EMAIL` in `index.html`).
3. Password: choose a strong one and keep it safe. Tick **Auto Confirm User**. Click **Create user**.
4. Go back to **SQL Editor**, open a new query and run this again (it makes that user the admin):
```sql
insert into public.admins (user_id)
select id from auth.users where email = 'nrenga82@gmail.com'
on conflict (user_id) do nothing;
```
   (Running the whole `supabase-setup.sql` again does the same thing.)
5. Recommended: **Authentication > Sign In / Providers > Email** and turn OFF "Allow new users to sign up". Even if someone signed up, they could not change your website (they are not in `admins`), but there is no reason to allow it.

## 3. Check Storage (Storage)
1. Left menu: **Storage**. You should see a bucket named **media** marked **Public**.
2. If it is missing, run `supabase-setup.sql` again. If you prefer to create it by hand: **New bucket**, name `media`, switch **Public bucket** ON, save. Then run `supabase-setup.sql` once so the upload rules exist.
3. Your uploaded photos, videos, logos and resume PDF will appear inside this bucket (folders `photos`, `projects`, `logos`, `files`) after your first Save.
4. Upload limit is 50 MB per file (Supabase free plan). Compress bigger videos.

## 4. Upload the website and test
1. Upload `index.html` to your hosting (Netlify, Vercel, GitHub Pages, Cloudflare Pages…).
2. Open the site, click **Admin**, enter the password from step 2.
3. Change something, click **Save**. You should see "Saved. Your changes are now live on the website."
4. Refresh, log out and in, and open the site on your phone: the changes stay.
5. In Supabase, **Table Editor > site_content** shows one row (id 1) holding your content.

## Notes
- Login: the page uses the email in `ADMIN_EMAIL` and asks only for the password. Change the password anytime in **Dashboard > Password**.
- First save: the built-in photos inside the file are uploaded to Storage once, so the database stays small and the site loads fast.
- "Download backup" saves a JSON copy of your content (optional safety copy).
- If two people edit at the same time, the last Save wins.
- Old uploaded files stay in Storage after you replace them. You can delete them under **Storage > media**.
- Only the publishable key is used in the website. NEVER put a `sb_secret_...` or `service_role` key in `index.html`.

## Troubleshooting
| Message | What to do |
|---|---|
| "Wrong password, or the admin user does not exist yet" | Create the user (step 2), or re-type the password. |
| "This user is not confirmed" | Authentication > Users > open the user > Confirm user. |
| "This account is not an admin" / "permission denied" | Run the `insert into public.admins …` block (step 2, point 4). |
| "storage bucket "media" does not exist" | Run `supabase-setup.sql` (step 1). |
| "database table is missing" | Run `supabase-setup.sql` (step 1). |
| "this file type is not allowed" | Use JPG, PNG, WebP, GIF, SVG, MP4, WebM, MOV or PDF. |
| "the file is too large" | Compress it below 50 MB. |

## Work section (categories)
- The Work section has 5 fixed categories: 2D Animation, E-Learning, Motion Graphics, Graphic Design, 3D Modelling.
- The main Work page shows only these 5 tiles. Clicking a tile opens that category (link: `#work/2d-animation`, `#work/e-learning`, `#work/motion-graphics`, `#work/graphic-design`, `#work/3d-modelling`) with only its projects.
- To add a project or video: Admin > open a category on the site and click "+ Add project / video", or Dashboard > Work > "+ Add project / video to <category>".
- Uploaded thumbnails and videos are stored in Storage under `media/projects/<category>/`.
- Older projects saved as "3D Modeling" move to "3D Modelling"; "Explainer Videos" moved to "Motion Graphics" (change it with Edit if you prefer another category).
