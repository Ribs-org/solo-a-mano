-- Avisos de seguridad del linter de Supabase (0028, 0029 y 0011), revisados el 2026-12-22.
--
-- Estas cuatro funciones son SECURITY DEFINER y Supabase les da EXECUTE a anon y
-- authenticated por defecto, por eso aparecen en /rest/v1/rpc/. Pero todas
-- `returns trigger`: Postgres rechaza llamarlas fuera de un disparador
-- ("trigger functions can only be called as triggers"), así que hoy no se pueden
-- usar desde afuera. Se les quita el permiso igual, para que no dependa de eso.
--
-- Los disparadores siguen funcionando: Postgres revisa EXECUTE al crear el
-- disparador, no cada vez que se dispara.
revoke execute on function public.handle_new_user()           from public, anon, authenticated;
revoke execute on function public.recalc_artisan_rating()     from public, anon, authenticated;
revoke execute on function public.sync_artisan_verification() from public, anon, authenticated;
revoke execute on function public.mark_owner_as_artisan()     from public, anon, authenticated;

-- touch_updated_at no es SECURITY DEFINER y solo llama a now() (de pg_catalog,
-- que siempre se busca primero), así que no hay riesgo real. Se fija el
-- search_path para cerrar el aviso.
alter function public.touch_updated_at() set search_path = '';
