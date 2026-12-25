# Módulo I · BD — Banco de Dados I

Primeiro contato com banco de dados relacional: do modelo lógico à criação das tabelas, consultas e manutenção dos dados no SQL Server.

## Scripts

| Arquivo | Conteúdo |
|---|---|
| `dbATV01_BD1_190925_Filme.sql` | Produtoras, diretores e filmes, com chaves estrangeiras |
| `dbEX06_BD1_031025.sql` | Filtros, ordenação, funções de agregação, `ALTER TABLE` e `UPDATE` |
| `dbEX07_BD1_241025.sql` | Conversão e cálculo de datas |
| `dbEX08_BD1_071125.sql` | Numeração automática com `IDENTITY` e restrição `UNIQUE` |
| `dbATV03_BD1_281125.sql` | Funcionários, produtos e vendas, com reajuste de salário e situação do estoque |
| `Concessionaria.sql` | Projeto de prática: estoque, consumidores e compras de uma concessionária |

Os dados de pessoas são fictícios.

## Tecnologias

- SQL Server
- SQL Server Management Studio (SSMS)

## Como rodar

Abra o script no SSMS e execute um trecho de cada vez, começando pelo `CREATE DATABASE`. Se o `DROP DATABASE` do final avisar que o banco está em uso, execute `USE master;` antes.
