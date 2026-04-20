-- ============================================================
-- CHECK LIST 5S - DATABASE SCHEMA
-- Chạy file này trong Supabase SQL Editor
-- ============================================================

-- 1. BẢNG MACHINES (danh sách máy)
create table if not exists machines (
  id         uuid    default gen_random_uuid() primary key,
  name       text    not null,
  group_name text    not null default 'TCNC',
  order_num  int     default 0,
  is_active  boolean default true,
  created_at timestamptz default now()
);

-- 2. BẢNG CHECKLISTS (mỗi ngày 1 bản ghi)
create table if not exists checklists (
  id       uuid  default gen_random_uuid() primary key,
  date     date  not null unique,
  person   text  not null,
  saved_at timestamptz default now()
);

-- 3. BẢNG CHECKLIST_ROWS (kết quả từng máy)
create table if not exists checklist_rows (
  id            uuid default gen_random_uuid() primary key,
  checklist_id  uuid references checklists(id) on delete cascade,
  machine_id    uuid references machines(id),
  machine_name  text not null,
  group_name    text,
  ban_result    text check (ban_result in ('dat','khong')),
  vi_tri_result text check (vi_tri_result in ('dat','khong')),
  note          text default '',
  created_at    timestamptz default now()
);

-- 4. BẢNG ROW_PHOTOS (ảnh đính kèm)
create table if not exists row_photos (
  id        uuid default gen_random_uuid() primary key,
  row_id    uuid references checklist_rows(id) on delete cascade,
  photo_url text not null,
  created_at timestamptz default now()
);

-- ============================================================
-- BẬT RLS + CHO PHÉP TRUY CẬP CÔNG KHAI (nội bộ)
-- ============================================================
alter table machines       enable row level security;
alter table checklists     enable row level security;
alter table checklist_rows enable row level security;
alter table row_photos     enable row level security;

drop policy if exists "public_all" on machines;
drop policy if exists "public_all" on checklists;
drop policy if exists "public_all" on checklist_rows;
drop policy if exists "public_all" on row_photos;

create policy "public_all" on machines       for all using (true) with check (true);
create policy "public_all" on checklists     for all using (true) with check (true);
create policy "public_all" on checklist_rows for all using (true) with check (true);
create policy "public_all" on row_photos     for all using (true) with check (true);

-- ============================================================
-- TẠO STORAGE BUCKET CHO ẢNH
-- ============================================================
insert into storage.buckets (id, name, public)
values ('photos', 'photos', true)
on conflict (id) do nothing;

drop policy if exists "public_storage" on storage.objects;
create policy "public_storage" on storage.objects
  for all using (bucket_id = 'photos')
  with check (bucket_id = 'photos');