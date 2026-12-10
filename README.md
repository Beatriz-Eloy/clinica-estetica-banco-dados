# Sistema de Gestão — Clínica Estética (Banco de Dados)

Modelagem completa de um banco de dados relacional para um **sistema de gestão administrativa e controle de estoque de uma clínica estética**, desenvolvida em quatro Experiências Práticas de **Modelagem de Banco de Dados** (1º semestre de ADS, UNICID, 2026).

O cenário (minimundo) veio da minha rotina real de trabalho: cadastro de clientes, contratos de pacotes, comandas diárias de atendimento e baixa automática de insumos do estoque.

## O sistema

- **Clientes** — cadastro, contratos de pacotes de procedimentos, histórico de sessões
- **Profissionais** — esteticistas e biomédicas, com registro no conselho
- **Procedimentos** — catálogo de serviços, valor padrão e duração
- **Agendamentos** — sessões marcadas, ligando cliente, profissional e procedimento
- **Produto_Estoque** — insumos e dermocosméticos, com saldo e validade

Escopo **excluso** (por decisão de projeto): processamento de pagamentos (cartão/PIX), emissão fiscal (NFS-e), folha de pagamento e comissões.

## Etapas do projeto

### Experiência 1 — Minimundo
Visão geral, objetivos, escopo incluso/excluso, atores (recepcionista, profissional, gestor administrativo), processos (cadastro e contrato, atendimento com baixa automática de estoque, entrada de notas fiscais), entidades preliminares e exercícios de dado vs. informação e dados estruturados vs. não estruturados.

### Experiência 2 — DER
Diagrama Entidade-Relacionamento com 5 entidades, atributos com tipos, relacionamentos e cardinalidades 1:N (um cliente faz vários agendamentos; cada agendamento pertence a um único cliente, e assim por diante). O `Agendamento` é a entidade central, evitando relacionamentos N:M diretos.

### Experiência 3 — Normalização (1FN, 2FN, 3FN)
- **1FN:** o atributo composto `endereco_completo` foi decomposto em `logradouro`, `numero`, `bairro`, `cidade` e `cep`.
- **2FN:** todas as tabelas usam chaves primárias simples (ex.: `id_cliente`), então não há dependência parcial.
- **3FN:** sem dependências transitivas — dados de cliente/profissional/procedimento não são repetidos dentro de `Agendamento`; ficam nas suas tabelas e são ligados por chaves estrangeiras.

### Experiência 4 — Implementação em MySQL
Ambiente: MySQL Server + MySQL Workbench, porta 3306, schema `clinica_estetica` (`utf8mb4`). Scripts de criação, inserção, consultas com `JOIN`, atualização e exclusão — todos no arquivo `clinica_estetica.sql`.

## Arquivos

- `clinica_estetica.sql` — DDL (criação do banco e das 5 tabelas), INSERTs de exemplo, SELECTs com JOIN, UPDATEs e DELETEs com `WHERE`
- `README.md` — este documento

## Como rodar

```sql
-- No MySQL Workbench, execute o arquivo na ordem:
-- 1. CREATE DATABASE + CREATE TABLE
-- 2. INSERT
-- 3. SELECT
-- 4. UPDATE
-- 5. DELETE
SOURCE clinica_estetica.sql;
```

Ou, pelo terminal:

```bash
mysql -u root -p < clinica_estetica.sql
```

> Os dados de exemplo (nomes, e-mails e telefones) são **fictícios**, criados apenas para o trabalho da faculdade.

## O que eu aprendi

- Transformar uma rotina administrativa real em entidades, atributos e relacionamentos
- Normalizar um modelo até a 3FN e explicar cada decisão
- Escrever SQL com ordem correta (primeiro as tabelas independentes, depois as dependentes) e respeitar chaves estrangeiras
- Usar `WHERE` com chave primária para atualizar/apagar só o registro certo
- Próximo passo: praticar JOINs de memória e ganhar fluência no MySQL Workbench e no BRModelo
