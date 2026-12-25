CREATE DATABASE [dbEX06_DB01_031025];

USE [dbEX06_DB01_031025];

CREATE TABLE TB_ALUNO (
MAT_ALUNO INT NOT NULL PRIMARY KEY,
NOME_ALUNO VARCHAR (60) NOT NULL,
SEXO_ALUNO CHAR (1) NOT NULL,
NOTA_ALUNO NUMERIC (3,1) NOT NULL);

SELECT * FROM TB_ALUNO;

INSERT INTO TB_ALUNO (MAT_ALUNO, NOME_ALUNO, SEXO_ALUNO, NOTA_ALUNO) VALUES
(34567, 'Ana Paula', 'F', 9.3),
(34817, 'Lucas', 'M', 6.2),
(34938, 'Igor', 'M', 5.7),
(35947, 'João Pedro', 'M', 7.9);

SELECT NOME_ALUNO, NOTA_ALUNO FROM TB_ALUNO;

SELECT NOME_ALUNO, NOTA_ALUNO FROM TB_ALUNO WHERE SEXO_ALUNO= 'F';
/*Seleciona usando filtro de pesquisa*/

SELECT NOME_ALUNO, NOTA_ALUNO FROM TB_ALUNO ORDER BY NOTA_ALUNO DESC;
SELECT NOME_ALUNO, NOTA_ALUNO FROM TB_ALUNO ORDER BY NOTA_ALUNO ASC;
SELECT NOME_ALUNO, NOTA_ALUNO FROM TB_ALUNO ORDER BY NOTA_ALUNO; 
/*vem como padrão crescente(default)*/

SELECT * FROM TB_ALUNO ORDER BY NOTA_ALUNO DESC;

SELECT MAX(NOTA_ALUNO) AS MAIOR_NOTA FROM TB_ALUNO
/*Essa função retorna o maior valor da coluna*/

SELECT MIN(NOTA_ALUNO) AS MENOR_NOTA FROM TB_ALUNO
/*Essa função retorna o menor valor da coluna*/

SELECT AVG (NOTA_ALUNO) AS MEDIA_NOTA FROM TB_ALUNO
/*Essa função retorna a média da coluna*/

SELECT COUNT(1) AS QTD_ALUNO FROM TB_ALUNO
/*Retorna o número de ocorrência(nesse caso ele está contado de 1 em 1 mas a casos que não á necessidade de colocar)*/
SELECT COUNT(1) AS QTD_ALUNO FROM TB_ALUNO WHERE SEXO_ALUNO = 'F' 
/*Retorna o número de ocorrência(nesse caso ele está contado de 1 em mas a casos que não á necessidade de colocar) com o filtro*/

ALTER TABLE TB_ALUNO DROP COLUMN SEXO_ALUNO;
/*Excluiu um campo, coluna no banco de dados*/

SELECT * FROM TB_ALUNO;

ALTER TABLE TB_ALUNO ADD STATUS_ALUNO VARCHAR (35);
/*Comando permite a inclução de uma coluna, mas sem ser obrigatório*/

UPDATE TB_ALUNO SET STATUS_ALUNO = 'Cursando';
/*Atualizar o registro*/
UPDATE TB_ALUNO SET STATUS_ALUNO = 'Aprovado' Where NOTA_ALUNO >= 7;
UPDATE TB_ALUNO SET STATUS_ALUNO = 'Reprovado' Where NOTA_ALUNO < 5;
UPDATE TB_ALUNO SET STATUS_ALUNO = 'Exame' Where NOTA_ALUNO >= 5 AND NOTA_ALUNO < 7;
/*Atualiza com filtros*/

ALTER TABLE TB_ALUNO ALTER COLUMN STATUS_ALUNO VARCHAR(40) NOT NULL;
/*Modifica um campo do banco de dados já criado*/
DROP TABLE TB_ALUNO;
DROP DATABASE [dbEX06_DB01_031025];
