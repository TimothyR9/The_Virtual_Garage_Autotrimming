# Supabase backend setup

1. Create a Supabase project.
2. Install the Supabase CLI and run `supabase login`.
3. From this project folder run `supabase link --project-ref YOUR_PROJECT_REF`.
4. Apply schema: `supabase db push` (or run `schema.sql` in the SQL editor).
5. Create a private Storage bucket named `booking-photos`.
6. Set secrets listed in the root README.
7. Deploy functions:
   - `supabase functions deploy create-checkout`
   - `supabase functions deploy payfast-itn`
   - `supabase functions deploy create-booking`
   - `supabase functions deploy contact-message`
8. Configure the PayFast ITN URL to `https://YOUR_PROJECT.supabase.co/functions/v1/payfast-itn`.
9. Test using PayFast sandbox. Validate signatures, ITN source and amounts against the current PayFast documentation before production.

## Production checklist

- Restrict administrator accounts using the `profiles.is_admin` flag and RLS.
- Create the first admin profile manually after signing up the admin through Supabase Auth.
- Configure email sender domain with Resend.
- Configure a scheduled task to release expired booking holds.
- Add verified product/vehicle catalogue data and server-side price records.
- Complete and test the frontend-to-function order and booking flow before launch.

The included frontend intentionally disables real payment initiation when the backend is not configured. Do not remove these checks as a substitute for backend implementation.
