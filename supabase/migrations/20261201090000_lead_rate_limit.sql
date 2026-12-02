-- Lead rate limit: at most 5 enquiries per email address per 10 minutes.
--
-- This is the part of 20261001090000_lead_hardening.sql that the live project was missing. That file also
-- re-creates private.notify_lead_webhook() as it was in October, which would overwrite the current version
-- (it has since been replaced by the mailer migration), so it must not be applied to a running project.
-- Only the rate-limit trigger is applied here. Safe to run more than once, and safe to run after lead_hardening
-- on a rebuild, because every statement is idempotent.
--
-- The two indexes in lead_hardening are left out on purpose: public.leads is small (20 rows), so the lookup is
-- instant, and a plain CREATE INDEX cannot be built CONCURRENTLY inside a migration. If leads grows into the
-- tens of thousands, add them outside a transaction:
--   create index concurrently leads_email_created_idx on public.leads (lower(email), created_at desc);
--
-- The app shows the refusal to the visitor (services/journeyService.ts submitEnquiry, error code P0001).

create or replace function private.limit_lead_rate()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select count(*) from public.leads l
        where lower(l.email) = lower(new.email) and l.created_at > now() - interval '10 minutes') >= 5 then
    raise exception 'Too many requests from this email address. Please try again in a few minutes.'
      using errcode = 'P0001';
  end if;
  return new;
end;
$$;

revoke all on function private.limit_lead_rate() from public, anon, authenticated;

drop trigger if exists leads_rate_limit on public.leads;
create trigger leads_rate_limit
  before insert on public.leads
  for each row execute function private.limit_lead_rate();
