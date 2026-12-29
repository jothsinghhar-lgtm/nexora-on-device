-- PROJECT NEXORA — Secure Supabase / PostgreSQL Schema
-- Keeps API keys & secrets out of the client. Uses strict Row-Level Security (RLS).

create extension if not exists "pgcrypto";

-- 1. User Profiles
create table if not exists public.profiles (
    id uuid primary key references auth.users(id) on delete cascade,
    display_name text not null check (char_length(display_name) between 1 and 80),
    role text not null default 'user' check (role in ('user', 'developer', 'admin')),
    preferred_language text not null default 'en',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Users can view own profile"
    on public.profiles for select using (auth.uid() = id);
create policy "Users can update own profile"
    on public.profiles for update using (auth.uid() = id)
    with check (auth.uid() = id and role = (select role from public.profiles where id = auth.uid()));

-- 2. Conversations & Messages
create table if not exists public.conversations (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users(id) on delete cascade,
    title text not null check (char_length(title) <= 160),
    model_id text,
    inference_mode text not null default 'local' check (inference_mode in ('local', 'manual_cloud')),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

alter table public.conversations enable row level security;

create policy "Users manage own conversations"
    on public.conversations for all using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

create table if not exists public.messages (
    id uuid primary key default gen_random_uuid(),
    conversation_id uuid not null references public.conversations(id) on delete cascade,
    user_id uuid not null references auth.users(id) on delete cascade,
    role text not null check (role in ('system', 'user', 'assistant', 'tool')),
    content text not null check (char_length(content) <= 65536),
    tokens_per_sec real,
    created_at timestamptz not null default now()
);

alter table public.messages enable row level security;

create policy "Users manage own messages"
    on public.messages for all using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

-- 3. Model Catalog Metadata (public read, admin write)
create table if not exists public.model_catalog (
    id text primary key,
    tier_name text not null,
    artifact_name text not null,
    weight_origin text not null check (weight_origin in ('nexora_pretrained', 'imported_base_weight')),
    license text not null,
    parameter_count text not null,
    quantization text not null,
    download_size_mb integer not null check (download_size_mb > 0),
    required_ram_mb integer not null check (required_ram_mb > 0),
    context_length integer not null check (context_length > 0),
    sha256 text not null,
    download_url text not null,
    languages text[] not null default '{}',
    capabilities text[] not null default '{}',
    version text not null,
    updated_at timestamptz not null default now()
);

alter table public.model_catalog enable row level security;

create policy "Anyone can browse model catalog"
    on public.model_catalog for select using (true);
create policy "Only admins can modify model catalog"
    on public.model_catalog for all using (
        exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
    );

-- 4. Training Experiments (no fake metrics; real runs only)
create table if not exists public.training_experiments (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    config_name text not null,
    status text not null check (status in ('queued', 'running', 'completed', 'failed', 'cancelled')),
    dataset_info text not null,
    hardware_summary text not null,
    latest_loss real,
    steps_completed integer not null default 0,
    checkpoint_path text,
    created_by uuid not null references auth.users(id),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

alter table public.training_experiments enable row level security;

create policy "Authenticated users read training experiments"
    on public.training_experiments for select using (auth.role() = 'authenticated');
create policy "Developers and admins manage experiments"
    on public.training_experiments for all using (
        exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('developer', 'admin'))
    );
