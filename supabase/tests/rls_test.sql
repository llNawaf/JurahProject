-- Row level security: who can see and change whose health data.
begin;
create extension if not exists pgtap with schema extensions;
set search_path = public, extensions;
select plan(12);

-- Synthetic users: two patients, one approved and one unapproved provider, one caregiver.
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-00000000000a', 'patient.a@example.com'),
  ('00000000-0000-0000-0000-00000000000b', 'patient.b@example.com'),
  ('00000000-0000-0000-0000-00000000000d', 'doctor@example.com'),
  ('00000000-0000-0000-0000-00000000000e', 'unapproved@example.com'),
  ('00000000-0000-0000-0000-00000000000c', 'caregiver@example.com');
insert into profiles (id, full_name) select id, email from auth.users where email like '%@example.com';
insert into user_roles values
  ('00000000-0000-0000-0000-00000000000d', 'provider', 'approved'),
  ('00000000-0000-0000-0000-00000000000e', 'provider', 'pending');
insert into patients (user_id, patient_identifier) values
  ('00000000-0000-0000-0000-00000000000a', '900001'),
  ('00000000-0000-0000-0000-00000000000b', '900002');
insert into providers (user_id) values
  ('00000000-0000-0000-0000-00000000000d'), ('00000000-0000-0000-0000-00000000000e');
insert into blood_sugar_entries (patient_id, value) select id, 100 from patients;

create function pg_temp.act_as(u text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', '00000000-0000-0000-0000-00000000000' || u, 'role', 'authenticated')::text, true);
$$;

set local role authenticated;

select pg_temp.act_as('a');
select is((select count(*) from blood_sugar_entries), 1::bigint, 'a patient sees only their own readings');
select is((select count(*) from patients), 1::bigint, 'a patient cannot list other patients');

select pg_temp.act_as('d');
select is((select count(*) from blood_sugar_entries), 0::bigint, 'an unlinked provider sees nothing');
select lives_ok($$ select link_patient_by_identifier('900001') $$, 'an approved provider can link a patient');
select is((select count(*) from blood_sugar_entries), 1::bigint, 'and then sees only that patient');

select pg_temp.act_as('e');
select throws_ok($$ select link_patient_by_identifier('900001') $$,
  'Only approved providers can link patients');
update user_roles set status = 'approved' where user_id = auth.uid();
select is((select status from user_roles where user_id = auth.uid()), 'pending',
  'a provider cannot approve themselves');

select pg_temp.act_as('c');
select lives_ok($$ select join_as_caregiver_by_identifier('900001') $$, 'a caregiver can request access');
select is((select count(*) from blood_sugar_entries), 0::bigint, 'a pending request gives no access');
select throws_ok(
  $$ select update_caregiver_link_status((select id from caregiver_patient_links), 'active') $$,
  'The other person has to accept this request');

select pg_temp.act_as('a');
select update_caregiver_link_status((select id from caregiver_patient_links), 'active');
select pg_temp.act_as('c');
select is((select count(*) from blood_sugar_entries), 1::bigint, 'access starts once the patient accepts');
select throws_ok(
  $$ insert into blood_sugar_entries (patient_id, value) select patient_id, 90 from caregiver_patient_links $$,
  '42501', null, 'a caregiver can read but not write');

select * from finish();
rollback;
