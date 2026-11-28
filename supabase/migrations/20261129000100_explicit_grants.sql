-- =====================================================================
--  Explicit table permissions
--  Older Supabase projects gave the API roles access to new tables automatically; newer
--  ones give none, so the website got "permission denied". State every permission here
--  so both behave the same. Row-level security still decides WHICH rows each role sees
--  or changes: these grants only open the door, the policies guard it.
--
--  When a later migration adds a table, grant it explicitly too.
-- =====================================================================

grant usage on schema public to anon, authenticated, service_role;

-- start from nothing for the two public API roles, then add back exactly what is needed
revoke all on all tables in schema public from anon, authenticated;

-- website content: everyone may read (RLS hides drafts and hidden rows); only admins can write (RLS)
grant select on
  public.profile, public.site_settings, public.stats, public.brands, public.certifications,
  public.services, public.process_steps, public.tools, public.about_facts, public.faqs,
  public.case_studies, public.case_study_images, public.testimonials
to anon, authenticated;

grant insert, update, delete on
  public.profile, public.site_settings, public.stats, public.brands, public.certifications,
  public.services, public.process_steps, public.tools, public.about_facts, public.faqs,
  public.case_studies, public.case_study_images, public.testimonials
to authenticated;

-- inbox: visitors get nothing (they can only call submit_contact_message()).
-- Admins read and delete, and may change only the status and private note.
grant select, delete on public.contact_messages to authenticated;
grant update (status, admin_note) on public.contact_messages to authenticated;

-- admins list: no API writes; RLS exposes no rows (is_admin() reads it internally)
grant select on public.admins to authenticated;

-- login_attempts: no API access at all (used only inside login_attempt_allowed())

grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;
