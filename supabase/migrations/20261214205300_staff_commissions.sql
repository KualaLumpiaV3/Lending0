begin;

alter table public.lending_settings
  add column if not exists default_staff_commission_rate numeric(5,2) not null default 30;

alter table public.lending_settings
  drop constraint if exists lending_settings_default_staff_commission_rate_check;
alter table public.lending_settings
  add constraint lending_settings_default_staff_commission_rate_check
  check (default_staff_commission_rate between 0 and 100);

alter table public.loans
  add column if not exists staff_commission_rate numeric(5,2) not null default 30;

alter table public.loans
  drop constraint if exists loans_staff_commission_rate_check;
alter table public.loans
  add constraint loans_staff_commission_rate_check
  check (staff_commission_rate between 0 and 100);

create or replace function public.set_new_loan_staff_commission_rate()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  select default_staff_commission_rate
  into new.staff_commission_rate
  from public.lending_settings
  where id = 1;

  if new.staff_commission_rate is null then
    raise exception 'The staff commission rate is not configured.';
  end if;

  return new;
end;
$$;

drop trigger if exists set_new_loan_staff_commission_rate on public.loans;
create trigger set_new_loan_staff_commission_rate
before insert on public.loans
for each row execute function public.set_new_loan_staff_commission_rate();

notify pgrst, 'reload schema';

commit;
