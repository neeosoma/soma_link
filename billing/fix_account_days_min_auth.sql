-- Fix: «дней в игре» (my_soma_account_days) считать от самого раннего входа
-- аккаунта, а не от текущей Auth-сессии.
--
-- Проблема: раньше функция брала created_at ТЕКУЩЕЙ Auth-сессии (auth.uid()).
-- Anonymous Auth создаёт новую сессию в каждом клиенте (браузер, Telegram,
-- перезаход, новое устройство), поэтому у одного профиля несколько
-- auth_id с разным created_at, и счётчик днёй менялся в зависимости от
-- клиента (браузер — 6, Telegram — 9 для одного аккаунта u_505b95ec6dd804db).
--
-- Решение: определить профиль текущего клиента через его связь (profile_uid),
-- а возраст считать от MIN(au.created_at) по ВСЕМ сессиям этого профиля.
-- Это реальный «первый вход» и константа для аккаунта на любом клиенте.
-- Возвращает только собственный stat (по профилю, связанному с auth.uid()),
-- чужих данных — нет.
create or replace function public.my_soma_account_days()
returns integer
language sql
stable
security definer
set search_path = ''
as $$
    select coalesce((
        select case
            when floor(extract(epoch from now() - min(au.created_at)) / 86400)::integer is null then 0
            else greatest(1, floor(extract(epoch from now() - min(au.created_at)) / 86400)::integer)
        end
          from soma_private.user_profile_bindings b
          join auth.users au on au.id = b.auth_id
         where b.profile_uid = (
               select b2.profile_uid
                 from soma_private.user_profile_bindings b2
                where b2.auth_id = auth.uid()
             )
    ), 0)::integer
$$;

revoke all on function public.my_soma_account_days() from public, anon, authenticated;
grant execute on function public.my_soma_account_days() to authenticated;
comment on function public.my_soma_account_days() is
    'Full days since THIS account profile first entered the game; counted from the earliest Auth session bound to the current profile, so it is constant across browser, Telegram and new devices. Per-account lifetime only, never another user data.';
