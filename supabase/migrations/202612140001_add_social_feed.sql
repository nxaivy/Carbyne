create table if not exists public.social_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  handle text not null unique check (handle ~ '^[a-z0-9_]{3,20}$'),
  display_name text not null check (char_length(display_name) between 1 and 40),
  avatar_url text,
  bio text not null default '' check (char_length(bio) <= 160),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.social_posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.social_profiles(user_id) on delete cascade,
  body text not null check (char_length(body) between 1 and 280),
  created_at timestamptz not null default now()
);

create table if not exists public.social_post_likes (
  post_id uuid not null references public.social_posts(id) on delete cascade,
  user_id uuid not null references public.social_profiles(user_id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table if not exists public.social_follows (
  follower_id uuid not null references public.social_profiles(user_id) on delete cascade,
  followed_id uuid not null references public.social_profiles(user_id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, followed_id),
  check (follower_id <> followed_id)
);

create table if not exists public.social_replies (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.social_posts(id) on delete cascade,
  author_id uuid not null references public.social_profiles(user_id) on delete cascade,
  body text not null check (char_length(body) between 1 and 280),
  created_at timestamptz not null default now()
);

create table if not exists public.social_bookmarks (
  post_id uuid not null references public.social_posts(id) on delete cascade,
  user_id uuid not null references public.social_profiles(user_id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create index if not exists social_posts_created_at_idx on public.social_posts (created_at desc);
create index if not exists social_posts_author_created_idx on public.social_posts (author_id, created_at desc);
create index if not exists social_post_likes_user_idx on public.social_post_likes (user_id);
create index if not exists social_follows_followed_idx on public.social_follows (followed_id);
create index if not exists social_replies_post_created_idx on public.social_replies (post_id, created_at);
create index if not exists social_bookmarks_user_created_idx on public.social_bookmarks (user_id, created_at desc);

alter table public.social_profiles enable row level security;
alter table public.social_posts enable row level security;
alter table public.social_post_likes enable row level security;
alter table public.social_follows enable row level security;
alter table public.social_replies enable row level security;
alter table public.social_bookmarks enable row level security;

create policy "Social profiles are publicly readable"
  on public.social_profiles for select to anon, authenticated using (true);
create policy "Users create their own social profile"
  on public.social_profiles for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "Users update their own social profile"
  on public.social_profiles for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Social posts are publicly readable"
  on public.social_posts for select to anon, authenticated using (true);
create policy "Users create their own posts"
  on public.social_posts for insert to authenticated
  with check ((select auth.uid()) = author_id);
create policy "Users update their own posts"
  on public.social_posts for update to authenticated
  using ((select auth.uid()) = author_id)
  with check ((select auth.uid()) = author_id);
create policy "Users delete their own posts"
  on public.social_posts for delete to authenticated
  using ((select auth.uid()) = author_id);

create policy "Post likes are publicly readable"
  on public.social_post_likes for select to anon, authenticated using (true);
create policy "Users like posts as themselves"
  on public.social_post_likes for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "Users remove their own likes"
  on public.social_post_likes for delete to authenticated
  using ((select auth.uid()) = user_id);

create policy "Follows are publicly readable"
  on public.social_follows for select to anon, authenticated using (true);
create policy "Users follow as themselves"
  on public.social_follows for insert to authenticated
  with check ((select auth.uid()) = follower_id and follower_id <> followed_id);
create policy "Users unfollow as themselves"
  on public.social_follows for delete to authenticated
  using ((select auth.uid()) = follower_id);

create policy "Replies are publicly readable"
  on public.social_replies for select to anon, authenticated using (true);
create policy "Users create replies as themselves"
  on public.social_replies for insert to authenticated
  with check ((select auth.uid()) = author_id);
create policy "Users delete their own replies"
  on public.social_replies for delete to authenticated
  using ((select auth.uid()) = author_id);

create policy "Users read their own bookmarks"
  on public.social_bookmarks for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "Users create their own bookmarks"
  on public.social_bookmarks for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "Users delete their own bookmarks"
  on public.social_bookmarks for delete to authenticated
  using ((select auth.uid()) = user_id);

grant select on public.social_profiles, public.social_posts, public.social_post_likes,
  public.social_follows, public.social_replies to anon, authenticated;
grant insert, update on public.social_profiles to authenticated;
grant insert, update, delete on public.social_posts to authenticated;
grant insert, delete on public.social_post_likes, public.social_follows,
  public.social_replies, public.social_bookmarks to authenticated;
grant select, insert, delete on public.social_bookmarks to authenticated;
