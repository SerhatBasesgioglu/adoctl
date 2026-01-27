PRAGMA foreign_keys = on;
create table if not exists projects (
  id text primary key,
  name text not null
);

create table if not exists repos (
  id text primary key,
  project_id text not null,
  name text not null,
  foreign key(project_id) references projects(id)
);

create table if not exists hook_subscriptions (
  id text primary key,
  project_id text not null,
  status text not null,
  event_type text not null,
  foreign key(project_id) references projects(id)
);
