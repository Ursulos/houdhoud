-- A executer une fois dans SQL Editor
alter table produits
  add column unite text not null default 'pièce',
  add column paquet text not null default '',
  add column contenance bigint not null default 1;
