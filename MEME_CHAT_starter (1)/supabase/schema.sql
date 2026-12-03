-- MEME CHAT database setup for Supabase
-- Run this entire file in Supabase SQL Editor.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 username text unique not null check (char_length(username) between 3 and 24),
 avatar_url text,
 created_at timestamptz default now()
);
create table if not exists public.rooms (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(name) between 1 and 40),
 created_by uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz default now()
);
create table if not exists public.room_members (
 room_id uuid references public.rooms(id) on delete cascade,
 user_id uuid references auth.users(id) on delete cascade,
 primary key(room_id,user_id)
);
create table if not exists public.messages (
 id uuid primary key default gen_random_uuid(),
 room_id text not null,
 user_id uuid not null references auth.users(id) on delete cascade,
 username text not null,
 content text not null check (char_length(content) between 1 and 2000),
 created_at timestamptz default now()
);
create table if not exists public.friend_requests (
 id uuid primary key default gen_random_uuid(),
 sender_id uuid not null references auth.users(id) on delete cascade,
 receiver_id uuid not null references auth.users(id) on delete cascade,
 status text not null default 'pending' check(status in ('pending','accepted','declined')),
 created_at timestamptz default now(),
 unique(sender_id,receiver_id)
);
create table if not exists public.invites (
 id uuid primary key default gen_random_uuid(),
 token text unique not null,
 created_by uuid not null references auth.users(id) on delete cascade,
 expires_at timestamptz default (now() + interval '7 days'),
 created_at timestamptz default now()
);
alter table public.profiles enable row level security;
alter table public.rooms enable row level security;
alter table public.room_members enable row level security;
alter table public.messages enable row level security;
alter table public.friend_requests enable row level security;
alter table public.invites enable row level security;
create policy "Profiles are visible to signed-in users" on public.profiles for select to authenticated using(true);
create policy "Users insert own profile" on public.profiles for insert to authenticated with check(auth.uid()=id);
create policy "Users update own profile" on public.profiles for update to authenticated using(auth.uid()=id) with check(auth.uid()=id);
create policy "Signed-in users can see rooms" on public.rooms for select to authenticated using(true);
create policy "Users create rooms" on public.rooms for insert to authenticated with check(auth.uid()=created_by);
create policy "Room creators can delete rooms" on public.rooms for delete to authenticated using(auth.uid()=created_by);
create policy "Members can view membership" on public.room_members for select to authenticated using(true);
create policy "Users can join as themselves" on public.room_members for insert to authenticated with check(auth.uid()=user_id);
create policy "Signed-in users read messages" on public.messages for select to authenticated using(true);
create policy "Users send as themselves" on public.messages for insert to authenticated with check(auth.uid()=user_id);
create policy "Users read requests they are part of" on public.friend_requests for select to authenticated using(auth.uid()=sender_id or auth.uid()=receiver_id);
create policy "Users send friend requests" on public.friend_requests for insert to authenticated with check(auth.uid()=sender_id and sender_id<>receiver_id);
create policy "Receiver responds to request" on public.friend_requests for update to authenticated using(auth.uid()=receiver_id) with check(auth.uid()=receiver_id);
create policy "Creator manages invites" on public.invites for all to authenticated using(auth.uid()=created_by) with check(auth.uid()=created_by);
-- Enable realtime for chat messages
alter publication supabase_realtime add table public.messages;
-- IMPORTANT: this starter schema is a baseline. Before a public launch, tighten
-- room/message policies to enforce room membership and add invite redemption RPC.
