-- Local development schema for Jurah.
--
-- Reconstructed from the queries and RPC calls in lib/ so the app can run against a
-- local Supabase stack. It is NOT an export of the hosted project's schema or policies.

-- ---------------------------------------------------------------- tables

create table public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  full_name  text not null default '',
  created_at timestamptz not null default now()
);

create table public.user_roles (
  user_id uuid not null references auth.users (id) on delete cascade,
  role    text not null check (role in ('patient', 'provider', 'caregiver')),
  status  text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  primary key (user_id, role)
);

-- The app's design notes use a short numeric ID that people read out to each other.
create sequence public.patient_identifier_seq start 1001;

create table public.patients (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null unique references auth.users (id) on delete cascade,
  patient_identifier text not null unique default nextval('public.patient_identifier_seq')::text,
  date_of_birth      date,
  weight_kg          numeric check (weight_kg > 0),
  created_at         timestamptz not null default now()
);

create table public.providers (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null unique references auth.users (id) on delete cascade,
  license_number text,
  created_at     timestamptz not null default now()
);

create table public.provider_patient_links (
  provider_id uuid not null references public.providers (id) on delete cascade,
  patient_id  uuid not null references public.patients (id) on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (provider_id, patient_id)
);

create table public.caregiver_patient_links (
  id                uuid primary key default gen_random_uuid(),
  patient_id        uuid not null references public.patients (id) on delete cascade,
  caregiver_user_id uuid not null references public.profiles (id) on delete cascade,
  initiated_by      text not null check (initiated_by in ('patient', 'caregiver')),
  status            text not null default 'pending' check (status in ('pending', 'active', 'rejected', 'revoked')),
  created_at        timestamptz not null default now(),
  unique (patient_id, caregiver_user_id)
);

create table public.appointments (
  id                          uuid primary key default gen_random_uuid(),
  patient_id                  uuid not null references public.patients (id) on delete cascade,
  created_by_provider_user_id uuid not null references auth.users (id) on delete cascade,
  title                       text not null,
  scheduled_time              timestamptz not null,
  status                      text not null default 'scheduled',
  notes                       text,
  created_at                  timestamptz not null default now()
);

create table public.medication_plans (
  id                          uuid primary key default gen_random_uuid(),
  patient_id                  uuid not null references public.patients (id) on delete cascade,
  created_by_provider_user_id uuid references auth.users (id) on delete set null,
  medication_name             text not null,
  dose_type                   text not null default 'pills',
  condition                   text not null default 'no_condition',
  amount                      text,
  unit                        text,
  frequency_per_day           int not null default 1 check (frequency_per_day > 0),
  start_date                  timestamptz not null,
  end_date                    timestamptz,
  notes                       text,
  created_at                  timestamptz not null default now()
);

create table public.dose_schedules (
  id                 uuid primary key default gen_random_uuid(),
  medication_plan_id uuid not null references public.medication_plans (id) on delete cascade,
  patient_id         uuid not null references public.patients (id) on delete cascade,
  scheduled_time     timestamptz not null,
  status             text not null default 'pending' check (status in ('pending', 'taken', 'missed', 'skipped')),
  skip_reason        text,
  status_updated_at  timestamptz,
  injection_site     text
);

create table public.blood_sugar_entries (
  id               uuid primary key default gen_random_uuid(),
  patient_id       uuid not null references public.patients (id) on delete cascade,
  value            numeric not null check (value > 0),
  unit             text not null default 'mg/dL',
  method           text,
  context_tag      text,
  "timestamp"      timestamptz not null default now(),
  next_measurement timestamptz,
  notes            text
);

create table public.blood_pressure_entries (
  id               uuid primary key default gen_random_uuid(),
  patient_id       uuid not null references public.patients (id) on delete cascade,
  systolic         int not null check (systolic > 0),
  diastolic        int not null check (diastolic > 0),
  unit             text not null default 'mmHg',
  "timestamp"      timestamptz not null default now(),
  next_measurement timestamptz,
  notes            text
);

create table public.weight_entries (
  id               uuid primary key default gen_random_uuid(),
  patient_id       uuid not null references public.patients (id) on delete cascade,
  value            numeric not null check (value > 0),
  unit             text not null default 'kg',
  "timestamp"      timestamptz not null default now(),
  next_measurement timestamptz,
  notes            text
);

create table public.patient_weight_goals (
  patient_id uuid primary key references public.patients (id) on delete cascade,
  goal_value numeric not null check (goal_value > 0),
  goal_unit  text not null default 'kg',
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------- access helpers
-- security definer so that policies can consult link tables without recursing into RLS.

create function public.is_own_patient(p uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.patients where id = p and user_id = auth.uid());
$$;

create function public.is_approved_provider() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.user_roles
                 where user_id = auth.uid() and role = 'provider' and status = 'approved');
$$;

create function public.is_linked_provider(p uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select public.is_approved_provider() and exists (
    select 1 from public.provider_patient_links l
    join public.providers pr on pr.id = l.provider_id
    where l.patient_id = p and pr.user_id = auth.uid());
$$;

create function public.is_active_caregiver(p uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.caregiver_patient_links
                 where patient_id = p and caregiver_user_id = auth.uid() and status = 'active');
$$;

create function public.can_view_patient(p uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select public.is_own_patient(p) or public.is_linked_provider(p) or public.is_active_caregiver(p);
$$;

-- A name is visible to its owner, to people they are linked with, and provider names to their patients.
create function public.can_view_profile(target uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select target = auth.uid()
    or exists (select 1 from public.patients p where p.user_id = target and public.can_view_patient(p.id))
    or exists (select 1 from public.provider_patient_links l
               join public.providers pr on pr.id = l.provider_id
               where pr.user_id = target and public.can_view_patient(l.patient_id))
    or exists (select 1 from public.caregiver_patient_links c
               where c.caregiver_user_id = target and public.is_own_patient(c.patient_id));
$$;

-- ---------------------------------------------------------------- row level security

alter table public.profiles                enable row level security;
alter table public.user_roles              enable row level security;
alter table public.patients                enable row level security;
alter table public.providers               enable row level security;
alter table public.provider_patient_links  enable row level security;
alter table public.caregiver_patient_links enable row level security;
alter table public.appointments            enable row level security;
alter table public.medication_plans        enable row level security;
alter table public.dose_schedules          enable row level security;
alter table public.blood_sugar_entries     enable row level security;
alter table public.blood_pressure_entries  enable row level security;
alter table public.weight_entries          enable row level security;
alter table public.patient_weight_goals    enable row level security;

create policy profiles_read   on public.profiles for select using (public.can_view_profile(id));
create policy profiles_insert on public.profiles for insert with check (id = auth.uid());
create policy profiles_update on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());

create policy roles_read on public.user_roles for select using (user_id = auth.uid());
-- Patients and caregivers are active immediately; a provider must wait for approval.
-- There is no update policy, so nobody can approve themselves.
create policy roles_insert on public.user_roles for insert with check (
  user_id = auth.uid()
  and ((role in ('patient', 'caregiver') and status = 'approved') or (role = 'provider' and status = 'pending')));

create policy patients_read   on public.patients for select using (user_id = auth.uid() or public.can_view_patient(id));
create policy patients_insert on public.patients for insert with check (user_id = auth.uid());
create policy patients_update on public.patients for update using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy providers_read   on public.providers for select using (
  user_id = auth.uid() or exists (select 1 from public.provider_patient_links l
                                  where l.provider_id = providers.id and public.can_view_patient(l.patient_id)));
create policy providers_insert on public.providers for insert with check (user_id = auth.uid());

create policy provider_links_read on public.provider_patient_links for select
  using (public.can_view_patient(patient_id));

create policy caregiver_links_read on public.caregiver_patient_links for select
  using (caregiver_user_id = auth.uid() or public.is_own_patient(patient_id));

create policy appointments_read on public.appointments for select using (public.can_view_patient(patient_id));
create policy appointments_insert on public.appointments for insert
  with check (created_by_provider_user_id = auth.uid() and public.is_linked_provider(patient_id));
create policy appointments_delete on public.appointments for delete
  using (public.is_linked_provider(patient_id));

create policy plans_read on public.medication_plans for select using (public.can_view_patient(patient_id));
create policy plans_insert on public.medication_plans for insert
  with check (created_by_provider_user_id = auth.uid() and public.is_linked_provider(patient_id));

create policy doses_read on public.dose_schedules for select using (public.can_view_patient(patient_id));
create policy doses_insert on public.dose_schedules for insert with check (public.is_linked_provider(patient_id));
-- Only the patient records whether a dose was taken.
create policy doses_update on public.dose_schedules for update
  using (public.is_own_patient(patient_id)) with check (public.is_own_patient(patient_id));

-- Health entries: written and removed by the patient, readable by their care team.
do $$
declare t text;
begin
  foreach t in array array['blood_sugar_entries', 'blood_pressure_entries', 'weight_entries', 'patient_weight_goals'] loop
    execute format('create policy %I on public.%I for select using (public.can_view_patient(patient_id))', t || '_read', t);
    execute format('create policy %I on public.%I for insert with check (public.is_own_patient(patient_id))', t || '_insert', t);
    execute format('create policy %I on public.%I for update using (public.is_own_patient(patient_id)) with check (public.is_own_patient(patient_id))', t || '_update', t);
    execute format('create policy %I on public.%I for delete using (public.is_own_patient(patient_id))', t || '_delete', t);
  end loop;
end $$;

-- ---------------------------------------------------------------- RPCs called by the app

create function public.link_patient_by_identifier(p_identifier text) returns void
language plpgsql security definer set search_path = '' as $$
declare v_provider uuid; v_patient uuid;
begin
  if not public.is_approved_provider() then raise exception 'Only approved providers can link patients'; end if;
  select id into v_provider from public.providers where user_id = auth.uid();
  select id into v_patient from public.patients where patient_identifier = upper(trim(p_identifier));
  if v_patient is null then raise exception 'No patient with that identifier'; end if;
  insert into public.provider_patient_links (provider_id, patient_id) values (v_provider, v_patient)
  on conflict do nothing;
end $$;

create function public.unlink_patient(p_patient_user_id uuid) returns void
language sql security definer set search_path = '' as $$
  delete from public.provider_patient_links l
  using public.providers pr, public.patients pa
  where l.provider_id = pr.id and l.patient_id = pa.id
    and pr.user_id = auth.uid() and pa.user_id = p_patient_user_id;
$$;

-- The identifier is the patient's: they invite a caregiver by the caregiver's own patient ID.
create function public.add_caregiver_by_identifier(p_identifier text) returns void
language plpgsql security definer set search_path = '' as $$
declare v_patient uuid; v_caregiver uuid;
begin
  select id into v_patient from public.patients where user_id = auth.uid();
  select user_id into v_caregiver from public.patients where patient_identifier = upper(trim(p_identifier));
  if v_patient is null or v_caregiver is null or v_caregiver = auth.uid() then
    raise exception 'No person with that identifier';
  end if;
  insert into public.caregiver_patient_links (patient_id, caregiver_user_id, initiated_by)
  values (v_patient, v_caregiver, 'patient');
end $$;

create function public.join_as_caregiver_by_identifier(p_identifier text) returns void
language plpgsql security definer set search_path = '' as $$
declare v_patient uuid;
begin
  select id into v_patient from public.patients
  where patient_identifier = upper(trim(p_identifier)) and user_id <> auth.uid();
  if v_patient is null then raise exception 'No patient with that identifier'; end if;
  insert into public.caregiver_patient_links (patient_id, caregiver_user_id, initiated_by)
  values (v_patient, auth.uid(), 'caregiver');
end $$;

-- Consent: only the side that did not send a request may accept it. Either side may end a link.
create function public.update_caregiver_link_status(p_link_id uuid, p_status text) returns void
language plpgsql security definer set search_path = '' as $$
declare v public.caregiver_patient_links; v_is_patient boolean; v_is_caregiver boolean;
begin
  select * into v from public.caregiver_patient_links where id = p_link_id;
  v_is_patient := v.id is not null and public.is_own_patient(v.patient_id);
  v_is_caregiver := coalesce(v.caregiver_user_id = auth.uid(), false);
  if not (v_is_patient or v_is_caregiver) then raise exception 'Not allowed'; end if;
  if p_status = 'active' then
    if v.status <> 'pending'
       or (v.initiated_by = 'patient' and not v_is_caregiver)
       or (v.initiated_by = 'caregiver' and not v_is_patient) then
      raise exception 'The other person has to accept this request';
    end if;
  elsif p_status not in ('rejected', 'revoked') then
    raise exception 'Unknown status';
  end if;
  update public.caregiver_patient_links set status = p_status where id = p_link_id;
end $$;

create function public.delete_appointment_by_provider(p_appointment_id uuid) returns void
language sql security definer set search_path = '' as $$
  delete from public.appointments
  where id = p_appointment_id and public.is_linked_provider(patient_id);
$$;

create function public.update_appointment_by_provider(p_appointment_id uuid, p_title text,
  p_scheduled_time timestamptz, p_notes text default null) returns void
language sql security definer set search_path = '' as $$
  update public.appointments set title = p_title, scheduled_time = p_scheduled_time, notes = p_notes
  where id = p_appointment_id and public.is_linked_provider(patient_id);
$$;

create function public.delete_medication_plan(p_plan_id uuid) returns void
language sql security definer set search_path = '' as $$
  delete from public.medication_plans where id = p_plan_id and public.is_linked_provider(patient_id);
$$;

create function public.update_medication_plan_by_provider(p_plan_id uuid, p_name text, p_amount text,
  p_unit text, p_condition text) returns void
language sql security definer set search_path = '' as $$
  update public.medication_plans set medication_name = p_name, amount = p_amount, unit = p_unit, condition = p_condition
  where id = p_plan_id and public.is_linked_provider(patient_id);
$$;

-- Patients of the calling provider who skipped three or more doses today.
create function public.get_skip3_alerts_for_provider(p_provider_user_id uuid)
returns table (patient_user_id uuid, patient_name text, skip_count bigint, skip_reasons text)
language sql stable security definer set search_path = '' as $$
  select pa.user_id, pf.full_name, count(*), string_agg(distinct d.skip_reason, ', ')
  from public.dose_schedules d
  join public.patients pa on pa.id = d.patient_id
  join public.profiles pf on pf.id = pa.user_id
  where p_provider_user_id = auth.uid() and public.is_linked_provider(pa.id)
    and d.status = 'skipped' and d.scheduled_time::date = current_date
  group by pa.user_id, pf.full_name
  having count(*) >= 3;
$$;

create function public.get_patient_skipped_doses_today(p_provider_user_id uuid, p_patient_user_id uuid)
returns table (medication_name text, skip_reason text)
language sql stable security definer set search_path = '' as $$
  select m.medication_name, d.skip_reason
  from public.dose_schedules d
  join public.medication_plans m on m.id = d.medication_plan_id
  join public.patients pa on pa.id = d.patient_id
  where p_provider_user_id = auth.uid() and pa.user_id = p_patient_user_id
    and public.is_linked_provider(pa.id)
    and d.status = 'skipped' and d.scheduled_time::date = current_date;
$$;

create function public.delete_user_account() returns void
language sql security definer set search_path = '' as $$
  delete from auth.users where id = auth.uid();
$$;

-- Nothing here is meant for anonymous callers.
revoke execute on all functions in schema public from public, anon;
grant execute on all functions in schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage on sequence public.patient_identifier_seq to authenticated;
revoke all on all tables in schema public from anon;
