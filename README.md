# Atibyan Tech Academy — DMS with Supabase Backend
## Setup Guide (5 Steps)

---

### STEP 1 — Create Supabase Project
1. Go to https://supabase.com and sign up for free
2. Click **"New Project"**
3. Name it: `atibyan-dms`
4. Set a strong database password (save it!)
5. Choose a region close to Nigeria (e.g. **West EU** or **US East**)
6. Wait ~2 minutes for provisioning

---

### STEP 2 — Run the Database Schema
1. In your Supabase dashboard, click **SQL Editor** in the left sidebar
2. Click **"New query"**
3. Open the file `supabase_schema.sql` from this folder
4. Copy the entire contents and paste into the SQL Editor
5. Click **"Run"** (green button)
6. You should see: *"Success. No rows returned"*

This creates all 7 tables, row-level security policies, and seed data (5 programs).

---

### STEP 3 — Get Your API Keys
1. In Supabase dashboard, go to **Settings → API**
2. Copy your **Project URL** (looks like: `https://xyzxyz.supabase.co`)
3. Copy your **anon/public key** (a long JWT string)

---

### STEP 4 — Configure index.html
Open `index.html` in any text editor and find these two lines near the top:

```javascript
const SUPABASE_URL  = 'YOUR_SUPABASE_URL';
const SUPABASE_ANON = 'YOUR_SUPABASE_ANON_KEY';
```

Replace with your actual values:

```javascript
const SUPABASE_URL  = 'https://xyzxyz.supabase.co';
const SUPABASE_ANON = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
```

Save the file.

---

### STEP 5 — Disable Email Confirmation (for easier testing)
By default Supabase requires email confirmation before login.
To disable during development:
1. Go to **Authentication → Settings → Email Auth**
2. Toggle OFF **"Enable email confirmations"**
3. Save

*(You can re-enable this in production and set up your SMTP)*

---

### STEP 6 — Deploy to Netlify + Connect Your Domain

**Deploy:**
1. Go to https://netlify.com → Create free account
2. Click **"Add new site" → "Deploy manually"**
3. Drag and drop the entire `atibyan-dms` folder
4. Your site goes live instantly at a `.netlify.app` URL

**Connect Whogohost domain:**
1. In Netlify: Site Settings → Domain Management → Add custom domain
2. Type your domain (e.g. `dms.atibyantech.com`)
3. Netlify shows you a **CNAME record** to add

4. In Whogohost: My Domains → Manage → DNS Management → Add Record:
   - Type: `CNAME`
   - Host: `dms` (or `app`, whatever subdomain you want)
   - Value: your Netlify URL (e.g. `amazing-name-123.netlify.app`)
   - TTL: `3600`

5. Wait 15–60 minutes for DNS propagation
6. Netlify auto-provisions a free SSL certificate

---

### Create First Admin Account
1. Open your deployed site
2. Click **Register**
3. Select **Admin** role
4. Fill in your details and create the account
5. Sign in — you'll have full access

---

### Optional: Fix Supabase Auth Redirect URL
For the deployed site, tell Supabase where to redirect after email confirmation:
1. Supabase → Authentication → URL Configuration
2. Set **Site URL** to your live domain (e.g. `https://dms.atibyantech.com`)
3. Add it to **Redirect URLs** list too

---

### File Structure
```
atibyan-dms/
├── index.html          ← Main app (edit SUPABASE_URL and SUPABASE_ANON)
├── supabase_schema.sql ← Run this in Supabase SQL Editor
└── README.md           ← This file
```

---

### Support
For Supabase issues: https://supabase.com/docs
For Netlify issues: https://docs.netlify.com
For DNS issues: Whogohost live chat support
