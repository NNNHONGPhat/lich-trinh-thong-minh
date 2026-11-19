-- Schema cho app "Gợi ý lịch trình thông minh theo thói quen".
-- Chạy trong Supabase Dashboard -> SQL Editor.

-- Hồ sơ thói quen (lưu dạng jsonb để dễ thêm trường mới).
create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users on delete cascade,
  habits jsonb not null,
  updated_at timestamptz not null default now()
);

-- Địa điểm du lịch (dữ liệu dùng chung, ai cũng đọc được).
-- Nếu bảng trống, app dùng dữ liệu mẫu trong lib/data/sample_places.dart.
create table if not exists public.places (
  id text primary key,
  name text not null,
  city text not null,
  category text not null,
  description text not null default '',
  lat double precision not null,
  lng double precision not null,
  open_minute int not null default 0,
  close_minute int not null default 1440,
  duration_minutes int not null default 60,
  cost int not null default 0,
  rating real not null default 4.0
);
create index if not exists places_city_idx on public.places (city);

-- Thông tin xác minh: chỉ khi có verified_at thì app mới hiển thị giá như giá chính xác.
alter table public.places add column if not exists address text;
alter table public.places add column if not exists source text;        -- link nguồn chính thức
alter table public.places add column if not exists verified_at timestamptz;

-- Lịch trình (du lịch hoặc hằng ngày); các mục lưu trong cột items (jsonb).
create table if not exists public.plans (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  kind text not null check (kind in ('travel', 'daily')),
  title text not null,
  start_date date not null,
  days int not null default 1,
  city text,
  items jsonb not null default '[]',
  unscheduled jsonb not null default '[]',
  created_at timestamptz not null default now()
);
create index if not exists plans_user_idx on public.plans (user_id, created_at);

-- Việc cần làm cho lịch hằng ngày.
create table if not exists public.tasks (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  title text not null,
  category text not null default 'personal',
  duration_minutes int not null default 60,
  priority int not null default 2 check (priority between 1 and 3),
  needs_focus boolean not null default false,
  fixed_start_minute int,
  date date,
  repeat_daily boolean not null default false,
  done boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists tasks_user_idx on public.tasks (user_id);

-- Lịch sử phản hồi: dữ liệu để app học thói quen.
create table if not exists public.feedback_events (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  mode text not null check (mode in ('travel', 'daily')),
  category text not null,
  start_minute int not null,
  action text not null check (action in ('done', 'skipped', 'rated')),
  rating int check (rating between 1 and 5),
  ref_id text,
  created_at timestamptz not null default now()
);
create index if not exists feedback_user_idx on public.feedback_events (user_id);

-- Row Level Security: mỗi người chỉ thấy dữ liệu của mình.
alter table public.profiles enable row level security;
alter table public.places enable row level security;
alter table public.plans enable row level security;
alter table public.tasks enable row level security;
alter table public.feedback_events enable row level security;

drop policy if exists "places readable" on public.places;
create policy "places readable" on public.places
  for select to authenticated using (true);

drop policy if exists "own profile" on public.profiles;
create policy "own profile" on public.profiles
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "own plans" on public.plans;
create policy "own plans" on public.plans
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "own tasks" on public.tasks;
create policy "own tasks" on public.tasks
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "own feedback" on public.feedback_events;
create policy "own feedback" on public.feedback_events
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- =====================================================================
-- Thói quen hằng ngày: check-in, chuỗi ngày (streak), XP, Freeze Streak
-- =====================================================================

-- Hồ sơ: nhịp sinh hoạt, tuỳ chọn chuyến đi, điểm XP / Freeze.
alter table public.profiles alter column habits drop not null;
alter table public.profiles add column if not exists routine jsonb;
alter table public.profiles add column if not exists trip_prefs jsonb;
alter table public.profiles add column if not exists stats jsonb;

create table if not exists public.habits (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null,
  category text not null default 'personal',
  weekdays int[] not null default '{1,2,3,4,5,6,7}',   -- 1 = Thứ Hai … 7 = Chủ Nhật
  reminder_minute int check (reminder_minute between 0 and 1439),
  duration_minutes int not null default 30,
  rest_minutes int not null default 0,
  current_streak int not null default 0,
  best_streak int not null default 0,
  last_check_in date,
  total_check_ins int not null default 0,
  created_at timestamptz not null default now()
);
create index if not exists habits_user_idx on public.habits (user_id);

create table if not exists public.habit_checkins (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  habit_id text not null references public.habits on delete cascade,
  at timestamptz not null default now(),
  xp int not null default 0,
  streak int not null default 0,
  used_freeze boolean not null default false
);
create index if not exists habit_checkins_user_idx on public.habit_checkins (user_id, at);

alter table public.habits enable row level security;
alter table public.habit_checkins enable row level security;

drop policy if exists "own habits" on public.habits;
create policy "own habits" on public.habits
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "own checkins" on public.habit_checkins;
create policy "own checkins" on public.habit_checkins
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
alter table public.profiles add column if not exists favorites jsonb;

-- Dự án Supabase mới không tự cấp quyền cho Data API: cấp cho người đã đăng nhập
-- (RLS ở trên vẫn đảm bảo mỗi người chỉ thấy dữ liệu của mình).
grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;

-- Tổng ngân sách cả chuyến (VND) người dùng nhập; app chia đều theo số ngày.
alter table public.plans add column if not exists budget bigint;

-- Giá người dùng báo cho quán ăn / cà phê (VND mỗi người). Mỗi người một giá cho mỗi quán.
create table if not exists public.price_reports (
  place_id text not null,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  price int not null check (price between 1000 and 10000000),
  created_at timestamptz not null default now(),
  primary key (place_id, user_id)
);
create index if not exists price_reports_place_idx on public.price_reports (place_id, created_at desc);
alter table public.price_reports enable row level security;
drop policy if exists "read prices" on public.price_reports;
create policy "read prices" on public.price_reports for select to authenticated using (true);
drop policy if exists "own price" on public.price_reports;
create policy "own price" on public.price_reports
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update, delete on public.price_reports to authenticated;
