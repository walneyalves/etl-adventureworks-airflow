-- CREATE TABLES (dimensões e fato) para o DW no PostgreSQL
-- Ajuste tipos conforme necessário

CREATE TABLE IF NOT EXISTS dim_tempo (
    id_tempo SERIAL PRIMARY KEY,
    data DATE UNIQUE,
    dia INTEGER,
    mes INTEGER,
    ano INTEGER,
    trimestre INTEGER
);

CREATE TABLE IF NOT EXISTS dim_produto (
    id_produto INTEGER PRIMARY KEY,
    nome_produto TEXT,
    categoria TEXT,
    subcategoria TEXT,
    tamanho TEXT,
    cor TEXT
);

CREATE TABLE IF NOT EXISTS dim_cliente (
    id_cliente INTEGER PRIMARY KEY,
    nome TEXT,
    email TEXT,
    tipo_cliente TEXT
);

CREATE TABLE IF NOT EXISTS dim_territorio (
    id_territorio INTEGER PRIMARY KEY,
    nome_territorio TEXT,
    pais TEXT,
    regiao TEXT
);

CREATE TABLE IF NOT EXISTS fato_vendas (
    id_venda SERIAL PRIMARY KEY,
    id_tempo INTEGER REFERENCES dim_tempo(id_tempo),
    id_cliente INTEGER REFERENCES dim_cliente(id_cliente),
    id_produto INTEGER REFERENCES dim_produto(id_produto),
    id_territorio INTEGER REFERENCES dim_territorio(id_territorio),
    quantidade INTEGER,
    valor_unitario NUMERIC,
    valor_total NUMERIC,
    custo_unitario NUMERIC,
    lucro_total NUMERIC
);
