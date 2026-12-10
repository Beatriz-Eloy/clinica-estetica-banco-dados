-- ============================================================================
-- SISTEMA DE GESTÃO DE CLÍNICA ESTÉTICA — BANCO DE DADOS RELACIONAL
-- Autora: Beatriz Eloy da Silva — ADS, UNICID, 1º semestre (2026)
-- Modelagem de Banco de Dados — Experiências Práticas 1 a 4
-- SGBD: MySQL 8.0+ | Ferramenta: MySQL Workbench | Codificação: utf8mb4
-- Modelo normalizado até a 3FN.
-- Dados de exemplo FICTÍCIOS, criados apenas para o trabalho da faculdade.
-- Ordem de execução: 1. DDL | 2. INSERT | 3. SELECT | 4. UPDATE | 5. DELETE
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. CRIAÇÃO DO BANCO DE DADOS E DAS TABELAS (DDL)
-- ----------------------------------------------------------------------------

CREATE DATABASE IF NOT EXISTS clinica_estetica
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE clinica_estetica;

-- Tabela Clientes
-- 1FN: endereço decomposto em colunas atômicas
-- (logradouro, numero, bairro, cidade, cep).
CREATE TABLE IF NOT EXISTS Clientes (
    id_cliente      INT          NOT NULL AUTO_INCREMENT,
    nome            VARCHAR(100) NOT NULL,
    CPF             VARCHAR(14)  NOT NULL,
    telefone        VARCHAR(20)  NOT NULL,
    email           VARCHAR(100),
    data_nascimento DATE         NOT NULL,
    logradouro      VARCHAR(120) NOT NULL,
    numero          VARCHAR(10)  NOT NULL,
    bairro          VARCHAR(80)  NOT NULL,
    cidade          VARCHAR(80)  NOT NULL,
    cep             VARCHAR(10)  NOT NULL,
    PRIMARY KEY (id_cliente)
);

-- Tabela Profissional
CREATE TABLE IF NOT EXISTS Profissional (
    id_profissional  INT          NOT NULL AUTO_INCREMENT,
    nome             VARCHAR(100) NOT NULL,
    especialidade    VARCHAR(80)  NOT NULL,
    registro_conselho VARCHAR(30) NOT NULL,
    telefone         VARCHAR(20)  NOT NULL,
    PRIMARY KEY (id_profissional)
);

-- Tabela Procedimento (catálogo de serviços)
CREATE TABLE IF NOT EXISTS Procedimento (
    id_procedimento   INT            NOT NULL AUTO_INCREMENT,
    nome_procedimento VARCHAR(100)   NOT NULL,
    descricao         VARCHAR(255),
    valor_padrao      DECIMAL(10, 2) NOT NULL,
    duracao_minutos   INT            NOT NULL,
    PRIMARY KEY (id_procedimento)
);

-- Tabela Agendamento (entidade central: liga cliente, profissional e procedimento)
CREATE TABLE IF NOT EXISTS Agendamento (
    id_agendamento  INT            NOT NULL AUTO_INCREMENT,
    id_cliente      INT            NOT NULL,
    id_profissional INT            NOT NULL,
    id_procedimento INT            NOT NULL,
    data_hora       DATETIME       NOT NULL,
    status          VARCHAR(30)    NOT NULL,
    valor_cobrado   DECIMAL(10, 2) NOT NULL,
    forma_pagamento VARCHAR(40)    NOT NULL,
    PRIMARY KEY (id_agendamento),
    FOREIGN KEY (id_cliente)      REFERENCES Clientes (id_cliente),
    FOREIGN KEY (id_profissional) REFERENCES Profissional (id_profissional),
    FOREIGN KEY (id_procedimento) REFERENCES Procedimento (id_procedimento)
);

-- Tabela Produto_Estoque (insumos vinculados a um procedimento)
CREATE TABLE IF NOT EXISTS Produto_Estoque (
    id_produto      INT            NOT NULL AUTO_INCREMENT,
    id_procedimento INT            NOT NULL,
    nome_produto    VARCHAR(100)   NOT NULL,
    marca           VARCHAR(60)    NOT NULL,
    quantidade_atual INT           NOT NULL,
    validade        DATE           NOT NULL,
    PRIMARY KEY (id_produto),
    FOREIGN KEY (id_procedimento) REFERENCES Procedimento (id_procedimento)
);

-- ----------------------------------------------------------------------------
-- 2. INSERÇÃO DE DADOS (DML — INSERT)
-- Ordem hierárquica: 1º entidades independentes | 2º entidades dependentes
-- ----------------------------------------------------------------------------

-- 2.1 Clientes (entidade independente)
INSERT INTO Clientes
    (id_cliente, nome, CPF, telefone, email, data_nascimento,
     logradouro, numero, bairro, cidade, cep)
VALUES
    (1, 'Mariana Costa Silva',   '123.456.789-01', '(11) 98765-4321', 'mariana.costa@email.com',   '1992-05-14', 'Rua das Acácias',  '120',  'Jardim',       'Santo André', '09090-100'),
    (2, 'Fernanda Oliveira Lima','234.567.890-12', '(11) 97654-3210', 'fernanda.lima@email.com',   '1988-11-23', 'Avenida Portugal','850',  'Centro',       'Santo André', '09040-001'),
    (3, 'Camila Souza Mendes',   '345.678.901-23', '(11) 96543-2109', 'camila.mendes@email.com',   '1995-02-08', 'Rua Catequese',   '412',  'Vila Guiomar', 'Santo André', '09090-400'),
    (4, 'Juliana Ferreira Alves','456.789.012-34', '(11) 95432-1098', 'juliana.alves@email.com',   '1985-09-30', 'Rua das Figueiras','1030', 'Campestre',    'Santo André', '09080-370');

-- 2.2 Profissional (entidade independente)
INSERT INTO Profissional
    (id_profissional, nome, especialidade, registro_conselho, telefone)
VALUES
    (1, 'Dra. Beatriz Andrade', 'Biomédica Esteta',                  'CRBM-1 45892',      '(11) 99111-2233'),
    (2, 'Lucas Martins',        'Fisioterapeuta Dermatofuncional',   'CREFITO-3 198432-F','(11) 99222-3344'),
    (3, 'Patrícia Gomes',       'Esteticista e Cosmetóloga',         'TE-009841',         '(11) 99333-4455');

-- 2.3 Procedimento (entidade independente)
INSERT INTO Procedimento
    (id_procedimento, nome_procedimento, descricao, valor_padrao, duracao_minutos)
VALUES
    (1, 'Limpeza de Pele Profunda',       'Higienização, esfoliação, extração de comedões e máscara calmante.',            180.00, 60),
    (2, 'Aplicação de Toxina Botulínica', 'Procedimento injetável para suavização de linhas de expressão faciais.',        1250.00, 45),
    (3, 'Drenagem Linfática Corporal',    'Massagem terapêutica para redução de retenção hídrica e ativação circulatória.', 150.00, 50),
    (4, 'Peeling Químico Facial',         'Renovação celular controlada com ácidos específicos para uniformização da pele.', 320.00, 40);

-- 2.4 Produto_Estoque (dependente de Procedimento)
INSERT INTO Produto_Estoque
    (id_produto, id_procedimento, nome_produto, marca, quantidade_atual, validade)
VALUES
    (1, 1, 'Loção Emoliente Facial 500ml',   'Adcos',           15, '2027-08-20'),
    (2, 1, 'Máscara Calmante Azuleno 250g',  'Bioage',          10, '2027-06-15'),
    (3, 2, 'Toxina Botulínica Tipo A 100U',  'Botox Allergan',   8, '2027-03-10'),
    (4, 3, 'Creme de Massagem Drenante 1kg', 'Extratos da Terra', 12, '2027-11-05'),
    (5, 4, 'Solução Ácido Mandélico 30%',    'Tulípia',          6, '2027-05-18');

-- 2.5 Agendamento (dependente de Clientes, Profissional e Procedimento)
INSERT INTO Agendamento
    (id_agendamento, id_cliente, id_profissional, id_procedimento,
     data_hora, status, valor_cobrado, forma_pagamento)
VALUES
    (1, 1, 3, 1, '2026-11-25 09:00:00', 'Confirmado',  180.00, 'Cartão de Crédito'),
    (2, 2, 1, 2, '2026-11-25 14:30:00', 'Confirmado', 1200.00, 'PIX'),
    (3, 3, 2, 3, '2026-11-26 10:00:00', 'Concluído',   150.00, 'Cartão de Débito'),
    (4, 4, 1, 4, '2026-11-27 16:00:00', 'Agendado',    320.00, 'Cartão de Crédito'),
    (5, 1, 2, 3, '2026-11-28 11:00:00', 'Agendado',    150.00, 'Dinheiro');

-- ----------------------------------------------------------------------------
-- 3. CONSULTAS RELACIONAIS (DML — SELECT)
-- ----------------------------------------------------------------------------

-- Consulta 1: agenda completa com cliente, profissional e procedimento.
-- INNER JOIN múltiplo, filtro por status, ordenação por data, LIMIT 5.
SELECT
    a.id_agendamento,
    a.data_hora,
    c.nome AS cliente,
    c.telefone AS telefone_cliente,
    p.nome AS profissional,
    pr.nome_procedimento AS procedimento,
    a.valor_cobrado,
    a.status
FROM Agendamento a
INNER JOIN Clientes c       ON a.id_cliente      = c.id_cliente
INNER JOIN Profissional p   ON a.id_profissional = p.id_profissional
INNER JOIN Procedimento pr  ON a.id_procedimento = pr.id_procedimento
WHERE a.status IN ('Confirmado', 'Agendado')
ORDER BY a.data_hora ASC
LIMIT 5;

-- Consulta 2: ranking dos 3 procedimentos com maior valor cobrado
-- entre os atendimentos confirmados ou agendados.
SELECT
    a.id_agendamento,
    c.nome AS cliente,
    pr.nome_procedimento,
    a.valor_cobrado,
    a.forma_pagamento,
    a.status
FROM Agendamento a
INNER JOIN Clientes c      ON a.id_cliente      = c.id_cliente
INNER JOIN Procedimento pr ON a.id_procedimento = pr.id_procedimento
WHERE a.status IN ('Confirmado', 'Agendado')
ORDER BY a.valor_cobrado DESC
LIMIT 3;

-- ----------------------------------------------------------------------------
-- 4. ATUALIZAÇÃO CONDICIONAL (DML — UPDATE)
-- Todas as instruções usam WHERE com chave primária (PK).
-- ----------------------------------------------------------------------------

-- Atualização 1: reajuste do valor padrão da Limpeza de Pele Profunda.
UPDATE Procedimento
SET valor_padrao = 195.00
WHERE id_procedimento = 1;

-- Atualização 2: confirmação do atendimento da cliente Juliana.
UPDATE Agendamento
SET status = 'Concluído', forma_pagamento = 'PIX'
WHERE id_agendamento = 4;

-- Atualização 3: atualização cadastral (telefone e endereço) de uma cliente.
UPDATE Clientes
SET telefone = '(11) 98888-7766',
    logradouro = 'Rua das Palmeiras',
    numero = '340'
WHERE id_cliente = 2;

-- Atualização 4: baixa de consumo de insumo no estoque após atendimento.
UPDATE Produto_Estoque
SET quantidade_atual = quantidade_atual - 1
WHERE id_produto = 1;

-- ----------------------------------------------------------------------------
-- 5. EXCLUSÃO CONDICIONAL (DML — DELETE)
-- Ordem segura, respeitando a integridade referencial (FKs).
-- ----------------------------------------------------------------------------

-- Exclusão 1: remoção de um agendamento cancelado ou específico.
DELETE FROM Agendamento
WHERE id_agendamento = 5 AND status = 'Agendado';

-- Exclusão 2: descarte de um lote de produto vencido ou zerado.
DELETE FROM Produto_Estoque
WHERE id_produto = 5 AND validade < '2027-06-01';

-- Exclusão 3: exclusão segura de um cliente sem agendamentos vinculados.
DELETE FROM Clientes
WHERE id_cliente = 4
  AND id_cliente NOT IN (SELECT DISTINCT id_cliente FROM Agendamento);

-- Exclusão 4: remoção de um profissional sem atendimentos vinculados.
DELETE FROM Profissional
WHERE id_profissional = 3
  AND id_profissional NOT IN (SELECT DISTINCT id_profissional FROM Agendamento);
