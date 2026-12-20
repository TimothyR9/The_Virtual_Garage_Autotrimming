-- Run this once in Supabase SQL Editor after the original schema.sql.
alter table public.contact_enquiries
  add column if not exists enquiry_type text not null default 'general',
  add column if not exists quote_items jsonb not null default '[]'::jsonb;

alter table public.contact_enquiries
  drop constraint if exists contact_enquiries_enquiry_type_check;
alter table public.contact_enquiries
  add constraint contact_enquiries_enquiry_type_check
  check (enquiry_type in ('general','quote','booking'));

-- Visitors may submit enquiries, but cannot read, edit or delete any enquiry.
drop policy if exists "public submit enquiries" on public.contact_enquiries;
create policy "public submit enquiries"
on public.contact_enquiries
for insert
to anon, authenticated
with check (
  length(trim(name)) between 1 and 120
  and length(trim(email)) between 3 and 254
  and length(trim(subject)) between 1 and 160
  and length(trim(message)) between 1 and 5000
  and jsonb_typeof(quote_items) = 'array'
);

-- Only accounts marked is_admin=true can read enquiries (existing admin SELECT policy).
