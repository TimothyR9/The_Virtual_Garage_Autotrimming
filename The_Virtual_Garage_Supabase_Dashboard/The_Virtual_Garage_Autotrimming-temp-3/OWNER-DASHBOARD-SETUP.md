# The Virtual Garage — Supabase and owner dashboard setup

## What this update changes
- Corrects the Supabase API URL in `assets/js/config.js` for the project reference already present in the supplied file.
- Saves every contact, quote and restoration-booking enquiry into `public.contact_enquiries`.
- Keeps the existing Google Apps Script email notification.
- Adds a private `#/admin` owner login. It checks `profiles.is_admin` and reads records through Row Level Security.
- Displays enquiry/quote/booking requests and any actual reserved slots in `public.bookings`.

**Important:** The current customer booking form collects a preferred date/time and submits it as an enquiry. It does not reserve a real slot in `public.bookings` or confirm an appointment. Such requests appear under “Bookings & quote requests”. Do not describe them as confirmed bookings.

## Step 1 — Run the dashboard migration
1. Open your Supabase project.
2. Open SQL Editor → New query.
3. Open `supabase/dashboard-migration.sql` from this website folder.
4. Copy all its contents into SQL Editor and click Run.
5. Confirm there is no SQL error.

This adds the enquiry type and selected quote items columns and allows visitors to INSERT enquiries. Visitors are not allowed to read enquiries.

## Step 2 — Create the owner's login
1. In Supabase, open Authentication → Users.
2. Click Add user / Create new user.
3. Enter the owner's email and a strong password. Confirm the user if the dashboard offers that option.
4. Copy the user's UUID.
5. Open SQL Editor and run the following, replacing the UUID and name:

```sql
insert into public.profiles (id, full_name, is_admin)
values ('PASTE-AUTH-USER-UUID-HERE', 'The Virtual Garage Owner', true)
on conflict (id) do update set is_admin = true;
```

Do not give the owner a database password or service-role key. The owner signs into the website with this Auth email and password.

## Step 3 — Update GitHub
1. Replace the website files in your GitHub repository with the contents of this updated folder.
2. Commit the changes and wait for GitHub Pages to publish.
3. Open the website and go to `https://YOUR-WEBSITE-ADDRESS/#/admin`.
4. Sign in with the owner account.

The dashboard is not linked in the public navigation. Save the `#/admin` address as a bookmark.

## Step 4 — Test before going live
1. Submit a test general enquiry.
2. Submit a test quote request.
3. Submit a test restoration booking request.
4. Confirm each appears in the owner dashboard.
5. Confirm the Gmail notification still arrives.
6. Open the website in a private/incognito browser and try `#/admin` without signing in. It must not show any customer records.

## Step 5 — Edge Function deployment
The included `create-booking` function is for real appointment-slot holds. It is not currently called by the customer booking form, which treats date/time as a preferred appointment and stores it as an enquiry. Do not tell customers that a slot is reserved.

If you later activate real slot reservation, deploy only after configuring the function secrets and wiring the frontend:
- `SUPABASE_URL`
- `SUPABASE_SERVICE_ROLE_KEY`

Never place the service-role key in `assets/js/config.js`, GitHub, or browser code.

The payment functions are not required for the enquiry dashboard. Leave PayFast/payment functions disabled until payment integration is separately completed and tested.
