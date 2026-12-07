-- Run only after reviewing in Supabase SQL editor. Existing private data untouched.
begin;
create table public.sporliviq_circle_members (
 owner_id uuid not null references auth.users(id) on delete cascade,
 member_id uuid not null references auth.users(id) on delete cascade,
 primary key(owner_id,member_id), check(owner_id<>member_id)
);
create table public.sporliviq_circle_items (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
 author_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 category text not null check(category in ('Calendar','Shopping','Challenge','Workout','Recipe')),
 title text not null check(char_length(title) between 1 and 120),
 details text not null default '' check(char_length(details)<=4000),
 event_date date, done boolean not null default false, created_at timestamptz not null default now()
);
alter table public.sporliviq_circle_members enable row level security;
alter table public.sporliviq_circle_items enable row level security;
revoke all on public.sporliviq_circle_members,public.sporliviq_circle_items from anon,authenticated;
grant select,insert,delete on public.sporliviq_circle_members to authenticated;
grant select,insert,delete on public.sporliviq_circle_items to authenticated;
grant update(done) on public.sporliviq_circle_items to authenticated;
create policy circle_member_read on public.sporliviq_circle_members for select to authenticated using (owner_id=auth.uid() or member_id=auth.uid());
create policy circle_member_add on public.sporliviq_circle_members for insert to authenticated with check(owner_id=auth.uid());
create policy circle_member_remove on public.sporliviq_circle_members for delete to authenticated using(owner_id=auth.uid() or member_id=auth.uid());
create policy circle_item_read on public.sporliviq_circle_items for select to authenticated using(owner_id=auth.uid() or exists(select 1 from public.sporliviq_circle_members m where m.owner_id=sporliviq_circle_items.owner_id and m.member_id=auth.uid()));
create policy circle_item_add on public.sporliviq_circle_items for insert to authenticated with check(author_id=auth.uid() and (owner_id=auth.uid() or exists(select 1 from public.sporliviq_circle_members m where m.owner_id=sporliviq_circle_items.owner_id and m.member_id=auth.uid())));
create policy circle_item_tick on public.sporliviq_circle_items for update to authenticated using(owner_id=auth.uid() or exists(select 1 from public.sporliviq_circle_members m where m.owner_id=sporliviq_circle_items.owner_id and m.member_id=auth.uid())) with check(owner_id=auth.uid() or exists(select 1 from public.sporliviq_circle_members m where m.owner_id=sporliviq_circle_items.owner_id and m.member_id=auth.uid()));
create policy circle_item_delete on public.sporliviq_circle_items for delete to authenticated using(owner_id=auth.uid() or (author_id=auth.uid() and exists(select 1 from public.sporliviq_circle_members m where m.owner_id=sporliviq_circle_items.owner_id and m.member_id=auth.uid())));
commit;
