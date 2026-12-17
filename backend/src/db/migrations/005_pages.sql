-- 005_pages: the platform's own pages, written by the owner.
--
-- The body is stored as plain text, exactly as it was typed: it is Arabic prose
-- and any processing that touched it would mangle it. The client renders it.

create table if not exists pages (
  slug text primary key,
  title text not null,
  body text not null,
  published boolean not null default true,
  updated_at timestamptz not null default now(),
  updated_by text not null default 'owner',
  data jsonb not null
);
