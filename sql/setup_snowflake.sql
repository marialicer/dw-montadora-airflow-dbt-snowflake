-- =====================================================
-- Setup do Snowflake — Data Warehouse NovaDrive
-- Cria warehouse, database, schema e tabelas de staging
-- que recebem os dados do PostgreSQL via Airflow
-- =====================================================

-- 1. Warehouse
CREATE WAREHOUSE IF NOT EXISTS DEFAULT_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60          -- suspende após 1 min ocioso (economia de créditos)
    AUTO_RESUME = TRUE;

USE WAREHOUSE DEFAULT_WH;

-- 2. Database e schema
CREATE DATABASE IF NOT EXISTS novadrive;
USE DATABASE novadrive;

CREATE SCHEMA IF NOT EXISTS stage;
USE SCHEMA stage;

-- 3. Tabelas de staging (espelho das tabelas de origem)

CREATE TABLE IF NOT EXISTS veiculos (
    id_veiculos INTEGER,
    nome VARCHAR(255) NOT NULL,
    tipo VARCHAR(100) NOT NULL,
    valor DECIMAL(10, 2) NOT NULL,
    data_atualizacao TIMESTAMP_LTZ,
    data_inclusao TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS estados (
    id_estados INTEGER,
    estado VARCHAR(100) NOT NULL,
    sigla CHAR(2) NOT NULL,
    data_inclusao TIMESTAMP_LTZ,
    data_atualizacao TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS cidades (
    id_cidades INTEGER,
    cidade VARCHAR(255) NOT NULL,
    id_estados INTEGER NOT NULL,
    data_inclusao TIMESTAMP_LTZ,
    data_atualizacao TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS concessionarias (
    id_concessionarias INTEGER,
    concessionaria VARCHAR(255) NOT NULL,
    id_cidades INTEGER NOT NULL,
    data_inclusao TIMESTAMP_LTZ,
    data_atualizacao TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS vendedores (
    id_vendedores INTEGER,
    nome VARCHAR(255) NOT NULL,
    id_concessionarias INTEGER NOT NULL,
    data_inclusao TIMESTAMP_LTZ,
    data_atualizacao TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS clientes (
    id_clientes INTEGER,
    cliente VARCHAR(255) NOT NULL,
    endereco TEXT NOT NULL,
    id_concessionarias INTEGER NOT NULL,
    data_inclusao TIMESTAMP_LTZ,
    data_atualizacao TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS vendas (
    id_vendas INTEGER,
    id_veiculos INTEGER NOT NULL,
    id_concessionarias INTEGER NOT NULL,
    id_vendedores INTEGER NOT NULL,
    id_clientes INTEGER NOT NULL,
    valor_pago DECIMAL(10, 2) NOT NULL,
    data_venda TIMESTAMP_LTZ,
    data_inclusao TIMESTAMP_LTZ,
    data_atualizacao TIMESTAMP_LTZ
);