# 🔥 Free Fire Tournament — Complete Setup Guide

## 📁 Files in This Package

| File | Purpose |
|------|---------|
| `index.html` | Main tournament website (player-facing) |
| `admin.html` | Admin dashboard (your private panel) |
| `setup.sql` | Supabase database & storage setup |
| `README.md` | This guide |

---

## ⚡ Quick Start (15 minutes)

### STEP 1 — Create Supabase Project (Free)

1. Go to **https://supabase.com** → Sign Up (free)
2. Click **"New Project"**
3. Fill in:
   - **Project Name:** `ff-tournament`
   - **Database Password:** (save this!)
   - **Region:** South Asia (Singapore) — closest to India
4. Wait ~2 minutes for project to be ready

---

### STEP 2 — Get Your API Keys

1. In Supabase dashboard → **Settings** (gear icon) → **API**
2. Copy these two values:
   - **Project URL** → looks like `https://abcxyz.supabase.co`
   - **anon public** key → long string starting with `eyJ...`

---

### STEP 3 — Run Database Setup

1. In Supabase dashboard → **SQL Editor** → **New Query**
2. Open the `setup.sql` file from this package
3. Copy ALL the content and paste into SQL Editor
4. Click **RUN** (green button)
5. You should see: `total_teams: 0, verified_teams: 0...` at the bottom ✅

---

### STEP 4 — Configure HTML Files

Open BOTH `index.html` AND `admin.html` in a text editor (Notepad++, VS Code, etc.)

Find this section near the top of each file:

```javascript
// ============================================================
// 🔧 CONFIGURATION
// ============================================================
const SUPABASE_URL = 'https://YOUR_PROJECT_ID.supabase.co';
const SUPABASE_ANON_KEY = 'YOUR_ANON_PUBLIC_KEY';
```

Replace with your actual values:

```javascript
const SUPABASE_URL = 'https://abcxyz123.supabase.co';       // ← your URL
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI...'; // ← your anon key
```

Also in `admin.html`, change the admin password:
```javascript
const ADMIN_PASSWORD = 'ffclash2025admin'; // ← Change this to your own password!
```

**Save both files.**

---

### STEP 5 — Deploy / Host

#### Option A: Netlify (Recommended — Free)
1. Go to **https://netlify.com** → Sign Up
2. Drag and drop your folder (containing index.html + admin.html) onto the Netlify dashboard
3. Your site goes live instantly with a URL like `https://random-name.netlify.app`
4. Optional: Go to **Site Settings → Domain** to set a custom name like `ffclash2025.netlify.app`

#### Option B: Vercel (Free)
1. Go to **https://vercel.com** → Sign Up
2. Click **"Add New"** → **"Project"** → drag your folder
3. Deploy!

#### Option C: GitHub Pages (Free)
1. Create a GitHub account and new repository
2. Upload your files
3. Go to **Settings → Pages → Source: main branch**
4. Your site: `https://yourusername.github.io/repo-name`

---

### STEP 6 — Test Everything

1. Open your deployed `index.html`
2. Register a test team with Transaction ID: `TEST001`
3. Open `admin.html` → Login with your admin password
4. You should see the test registration appear ✅
5. Click **VERIFY** to confirm it works
6. Delete the test entry from Supabase dashboard if needed

---

## 🔐 Admin Dashboard Features

| Feature | How It Works |
|---------|-------------|
| Password login | Set `ADMIN_PASSWORD` in admin.html |
| View all registrations | Table with search & filter |
| Filter by status | All / Pending / Verified / Rejected |
| Verify payment | Click ✔ VERIFY button |
| Reject registration | Click ✘ REJECT button |
| View screenshot | Click 📸 View link |
| Team details popup | Click 👁 VIEW button |
| Live stats cards | Auto-updates every 60 seconds |

**Admin URL:** `https://your-site.netlify.app/admin.html`

---

## 📊 Database Table Reference

**Table name: `teams`**

| Column | Type | Notes |
|--------|------|-------|
| `id` | UUID | Auto-generated primary key |
| `team_name` | text | Required |
| `team_leader` | text | Required |
| `whatsapp_number` | text | Required, 10 digits |
| `player1_uid` | text | Required |
| `player2_uid` | text | Required |
| `player3_uid` | text | Required |
| `player4_uid` | text | Required |
| `substitute_uid` | text | Optional |
| `transaction_id` | text | Required, must be unique |
| `payment_screenshot` | text | URL to uploaded image |
| `payment_status` | text | pending / verified / rejected |
| `created_at` | timestamptz | Auto-set on insert |

---

## 🔧 Customization

### Change Tournament Date
In `index.html`, find:
```javascript
const target = new Date(); target.setDate(target.getDate()+5);
```
Change `+5` to however many days from now, or set a fixed date:
```javascript
const target = new Date('2025-12-25T18:00:00');
```

### Change Max Team Slots
In both `index.html` and `admin.html`:
```javascript
const MAX_TEAMS = 16; // Change to 32, 8, etc.
```

### Change Entry Fee / UPI ID
In `index.html`, search for `9585426039@upi` and replace with your UPI ID.

### Change Prize Amounts
In `index.html`, search for `₹1000` and `₹500` and update accordingly.

---

## ⚠️ Troubleshooting

| Problem | Fix |
|---------|-----|
| Form submits but no data in Supabase | Check SUPABASE_URL and ANON_KEY are correct |
| "Error: Failed to fetch" | Your Supabase project may be paused (free tier pauses after 1 week inactive) — visit dashboard to unpause |
| Screenshot upload fails | Check storage bucket `payment-screenshots` was created (re-run setup.sql) |
| Admin dashboard shows no data | Check the password is correct; check browser console for errors |
| Duplicate transaction ID error | This is intentional — prevents double registration |
| Slot count shows `--` | Supabase connection failed — check credentials |

---

## 🌐 Final Architecture

```
Player → index.html → Supabase API → teams table
                    ↓
             Storage bucket (screenshots)
                    ↓
         admin.html → View & Verify payments
                    ↓
          WhatsApp notification (manual)
```

---

## 📞 Need Help?

WhatsApp: **9585426039**

---

*Built with ❤️ for the Free Fire community*
