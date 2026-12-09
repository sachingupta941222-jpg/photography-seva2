# Photography Seva — starter project

A mobile-first, installable PWA for a photographers-only community. Built with HTML, CSS, JavaScript and Supabase.

## Included in this starter
- Email/password signup and login
- Photographer profile: name, city, phone, gear and specialization
- Browse and post photography jobs
- Apply to a job and start a direct conversation
- List camera/gear for daily rental and contact the owner
- One-to-one text chat with Supabase Realtime updates
- PWA manifest and service worker for installability

## 1. Create the Supabase backend
1. Go to https://supabase.com and create a project.
2. Open **SQL Editor → New query**.
3. Open `supabase.sql` from this project, copy all its contents, paste into SQL Editor and click **Run**.
4. Open **Project Settings → API** (or API Keys).
5. Copy the Project URL and the `anon` / publishable public key. Never use the `service_role` key in browser code.

## 2. Connect this app to Supabase
1. Open `app.js` in a code editor.
2. Replace `YOUR_SUPABASE_PROJECT_URL` with your Project URL.
3. Replace `YOUR_SUPABASE_ANON_KEY` with the anon/public key.
4. Save the file.

## 3. Authentication setting
For the easiest first test, in Supabase open **Authentication → Providers → Email** and decide whether to require email confirmation. If confirmation is enabled, members must verify their email before logging in. For production, keep email verification enabled and configure your site's allowed redirect URLs under **Authentication → URL Configuration**.

## 4. Test locally
Do not open `index.html` by double-clicking it. Use VS Code:
1. Install the **Live Server** extension.
2. Open the project folder.
3. Right-click `index.html` → **Open with Live Server**.
4. Sign up using a test email, then log in.
5. Test posting a job, applying, listing gear and chat with a second test account in another browser/private window.

## 5. Publish on GitHub Pages
1. Create a GitHub repository named `photography-seva`.
2. Upload all project files and folders to the repository root (not inside an extra nested folder).
3. Open repository **Settings → Pages**.
4. Under Build and deployment choose **Deploy from a branch**.
5. Choose branch `main`, folder `/ (root)`, then Save.
6. Wait for GitHub Pages to publish. Your site URL will look like `https://YOUR-GITHUB-USERNAME.github.io/photography-seva/`.
7. In Supabase → Authentication → URL Configuration, add that URL to **Site URL** and **Redirect URLs**. Also add your Live Server URL for local testing.
8. Open the published URL in Chrome on Android → browser menu → **Install app** or **Add to Home screen**.

## Important notes before real-world launch
- This is a functional starter, not a finished commercial marketplace.
- Phone numbers in this starter are visible to signed-in members through profile data. The UI text describes a more limited visibility rule, but a production release must enforce accepted-job/rental access with database views or a secure backend before collecting real users. Do not treat UI hiding as privacy protection.
- The current job application flow stores applications and opens a chat, but it does not yet provide a dedicated owner-side applicant review/acceptance screen. Add that before public launch.
- Chat supports text only. Image/file sharing, read receipts, typing indicators and push notifications are not included yet.
- Browser push notifications require HTTPS, a push subscription backend and VAPID keys; in-app realtime chat is included, but push alerts need a separate setup.
- Camera rental listings are peer-to-peer listings, not payment or booking escrow. Agree on identity, deposit, condition, pickup/return and damage terms safely.
- Add moderation/report/block tools and verify users before relying on listings or job offers.
- Never put the Supabase `service_role` key in `app.js` or any frontend file. Use only the anon/public key with Row Level Security enabled.
