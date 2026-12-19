-- Applied 2026-12-19 (efgckodcvtzrjiabcktf).
alter table public.institutions add column if not exists show_positions boolean not null default true;
-- institutions_guard_billing(): a school admin can edit the school's details but not plan, cycle,
-- limits, status, paid-through date, Paystack codes, sales agent, signup reference or is_active.
-- Master and service-role calls (auth.uid() is null) are unaffected. Full text in the Supabase migration.
