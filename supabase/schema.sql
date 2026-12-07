-- UniMate Multilingual System - Supabase PostgreSQL Schema
-- Matches technical specification (Pages 5, 7, 8, 11, 14)

create extension if not exists "pgcrypto";

create table if not exists lessons (
  id uuid primary key default gen_random_uuid(),
  unit_id uuid,
  position int not null,
  lesson_type text default 'standard' check (lesson_type in ('alphabet','templates','standard','silent_letters'))
);

create table if not exists lesson_translations (
  lesson_id uuid references lessons(id) on delete cascade,
  locale text check (locale in ('ar','en')),
  title text not null,
  explanation text not null,
  primary key (lesson_id, locale)
);

create table if not exists silent_letter_rules (
  id uuid primary key default gen_random_uuid(),
  pattern text not null,
  silent_letter text not null,
  position text check (position in ('start','middle','end'))
);

create table if not exists silent_rule_translations (
  rule_id uuid references silent_letter_rules(id) on delete cascade,
  locale text check (locale in ('ar','en')),
  condition text not null,
  reason text,
  exceptions text,
  primary key (rule_id, locale)
);

create table if not exists vocabulary (
  id uuid primary key default gen_random_uuid(),
  lesson_id uuid references lessons(id) on delete cascade,
  word_en text not null,
  translation_ar text not null,
  phonetic text,
  audio_us_url text,
  audio_uk_url text,
  kind text default 'word' check (kind in ('word','verb','phrase')),
  pronunciation_ar text,
  image_url text,
  tense text check (tense in ('present','past')),
  pair_id uuid,
  category text,
  silent_idx int[] default '{}',
  rule_id uuid references silent_letter_rules(id)
);

create table if not exists examples (
  id uuid primary key default gen_random_uuid(),
  vocabulary_id uuid references vocabulary(id) on delete cascade,
  sentence_en text not null,
  sentence_ar text not null
);

create table if not exists question_translations (
  question_id uuid,
  locale text check (locale in ('ar','en')),
  prompt text not null,
  options jsonb not null,
  explanation text,
  primary key (question_id, locale)
);

create table if not exists alphabet_letters (
  position smallint primary key,
  upper char(1) not null,
  lower char(1) not null,
  name_ar text not null,
  name_ar_uk text,
  phonetic text,
  letter_sound text,
  sound_speak_text text,
  sound_approx_ar text,
  pronunciation_guide_ar text,
  example_word text,
  example_meaning_ar text,
  example_emoji text,
  image_url text,
  audio_us_url text,
  audio_uk_url text
);

create table if not exists learning_levels (
  level_number int primary key,
  title_ar text not null,
  title_en text not null,
  subtitle_ar text not null,
  subtitle_en text not null,
  xp_reward int default 30,
  kind text not null
);

create table if not exists phonics_sounds (
  id uuid primary key default gen_random_uuid(),
  symbol text not null,
  category text check (category in ('short_vowel','long_vowel','consonant','digraph')),
  speak_text text not null,
  approx_ar text not null,
  guide_ar text,
  audio_us_url text,
  audio_uk_url text
);

create table if not exists phonics_syllables (
  id uuid primary key default gen_random_uuid(),
  consonant char(1) not null,
  vowel char(1) not null,
  syllable text not null,
  speak_text text not null,
  approx_ar text not null,
  is_real_word boolean default false,
  example_words jsonb default '[]'::jsonb,
  audio_us_url text,
  audio_uk_url text
);

create table if not exists word_building_items (
  id text primary key,
  word text not null,
  parts jsonb not null,
  part_sounds jsonb not null,
  phonetic text,
  meaning_ar text not null,
  emoji text,
  image_url text,
  level_number int references learning_levels(level_number),
  audio_us_url text,
  audio_uk_url text
);

create table if not exists student_level_progress (
  user_id uuid references auth.users(id) on delete cascade,
  level_number int references learning_levels(level_number),
  completed boolean default false,
  best_score int default 0,
  updated_at timestamptz default now(),
  primary key (user_id, level_number)
);

create table if not exists profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  ui_locale text default 'ar' check (ui_locale in ('ar','en')),
  explanation_lang text default 'ar' check (explanation_lang in ('ar','en')),
  audio_lang text default 'en' check (audio_lang in ('ar','en')),
  accent text default 'us' check (accent in ('us','uk')),
  updated_at timestamptz default now()
);
