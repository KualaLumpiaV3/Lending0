begin;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'staff-payment-qr',
  'staff-payment-qr',
  false,
  10485760,
  array['image/jpeg']
)
on conflict (id) do update
set public = false,
    file_size_limit = 10485760,
    allowed_mime_types = array['image/jpeg'];

drop policy if exists "Admins read staff payment QR codes" on storage.objects;
drop policy if exists "Admins upload staff payment QR codes" on storage.objects;

create policy "Admins read staff payment QR codes"
on storage.objects for select to authenticated
using (
  bucket_id = 'staff-payment-qr'
  and public.is_admin()
  and name in ('gotyme.jpg', 'maribank.jpg')
);

create policy "Admins upload staff payment QR codes"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'staff-payment-qr'
  and public.is_admin()
  and name in ('gotyme.jpg', 'maribank.jpg')
);

notify pgrst, 'reload schema';

commit;
