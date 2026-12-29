-- A executer une fois dans SQL Editor
alter table produits add column prix_gros bigint not null default 0;
alter table lignes_vente add column remise bigint not null default 0;
