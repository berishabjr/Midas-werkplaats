-- 03: werknemer archiveren (niet wissen) en opnieuw activeren.
-- Waarom niet wissen: de gewerkte uren moeten 5 jaar bewaard blijven.
create or replace function public.beheer_medewerker_actief(p_medewerker uuid, p_actief boolean) returns void
language plpgsql security definer set search_path = public, pg_temp as $$
begin
  if public.mijn_centrum() is null then raise exception 'geen_toegang'; end if;
  update public.medewerkers
     set actief = p_actief, geblokkeerd = false, mislukte_pogingen = 0
   where id = p_medewerker and centre_id = public.mijn_centrum();
  if not p_actief then
    delete from public.sessies where medewerker_id = p_medewerker;
  end if;
end $$;

revoke all on function public.beheer_medewerker_actief(uuid, boolean) from public, anon;
grant execute on function public.beheer_medewerker_actief(uuid, boolean) to authenticated;
