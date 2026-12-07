-- =====================================================================
-- Aula 7 · Resolução dos exercícios da Aula 3 (SELECT básico) · SQL SERVER
-- Commit e nunca desista · @CommiteNuncaDesista · Carla Guerra
--
-- Tabelas: as do módulo 0 (POPULA_TABS_SQLSERVER.sql).
-- "-- n linhas" = resultado esperado com esses dados.
-- No SSMS: seleciona a consulta e carrega em F5 (ou F5 para tudo).
-- =====================================================================


-- 1. Estrutura das tabelas USER_TABLES, USER_TAB_COLUMNS e SYSOBJECTS
-- USER_TABLES e USER_TAB_COLUMNS não existem no SQL Server: são do Oracle.
-- Os equivalentes são INFORMATION_SCHEMA.TABLES e INFORMATION_SCHEMA.COLUMNS.
EXEC sp_help 'INFORMATION_SCHEMA.TABLES';
EXEC sp_help 'INFORMATION_SCHEMA.COLUMNS';
EXEC sp_help 'sys.sysobjects';

-- Alternativa: só os nomes das colunas, sem linhas
SELECT TOP 0 * FROM sysobjects;


-- 2. Nome das tabelas do seu esquema                                  -- 7 linhas
SELECT table_name
  FROM INFORMATION_SCHEMA.TABLES
 WHERE table_type = 'BASE TABLE'
 ORDER BY table_name;
-- Sem o WHERE aparece também a visão EMP_DETAILS_VIEW (8 linhas).
-- Se já criaste outras tabelas na mesma base (por exemplo, as da
-- biblioteca da Aula 5), elas também aparecem.

-- O mesmo com SYSOBJECTS (type 'U' = tabela de utilizador)
SELECT name
  FROM sysobjects
 WHERE type = 'U'
 ORDER BY name;                                                        -- 7 linhas


-- 3. Conteúdo da tabela DEPARTMENTS                                    -- 27 linhas
SELECT *
  FROM departments;


-- 4. Nome do funcionário cujo EMPLOYEE_ID é 193                        -- Britney Everett
SELECT first_name, last_name
  FROM employees
 WHERE employee_id = 193;


-- 5. Funcionário(s) cujo LAST_NAME começa por G                        -- 8 linhas
SELECT first_name, last_name
  FROM employees
 WHERE last_name LIKE 'G%';
-- Gates, Gee, Geoni, Gietz, Grant (2), Greenberg, Greene
-- No SQL Server (instalação padrão) o LIKE não distingue maiúsculas:
-- 'g%' também devolve as 8 linhas. No Oracle, 'g%' devolve 0.


-- 6. Todos os funcionários do DEPARTMENT_ID 20                         -- 2 linhas
SELECT *
  FROM employees
 WHERE department_id = 20;
-- Michael Hartstein (201) e Pat Fay (202)


-- 7. Funções (JOB_ID) da tabela EMPLOYEES, sem duplicados              -- 19 linhas
SELECT DISTINCT job_id
  FROM employees
 ORDER BY job_id;


-- 8. Nome e função dos funcionários com salário entre 3000 e 5000     -- 25 linhas
SELECT first_name, last_name, job_id, salary
  FROM employees
 WHERE salary BETWEEN 3000 AND 5000;
-- BETWEEN inclui os limites: é o mesmo que salary >= 3000 AND salary <= 5000


-- 9. Nome e função de todos os funcionários, ordenados por HIRE_DATE   -- 107 linhas
SELECT first_name, last_name, job_id, hire_date
  FROM employees
 ORDER BY hire_date;
-- Primeiros: Steven King (1987-06-17), Jennifer Whalen, Neena Kochhar


-- 10. Nome, ID e ID do departamento, com outro cabeçalho nas colunas   -- 107 linhas
SELECT first_name + ' ' + last_name AS [Nome do funcionário],
       employee_id                  AS [ID do funcionário],
       department_id                AS [ID do departamento]
  FROM employees;
-- No SQL Server os cabeçalhos com espaços vão entre [ ] (ou entre aspas duplas).
-- Concatenar: + no SQL Server, || no Oracle.


-- 11. Funcionários do departamento 100, do maior para o menor salário  -- 6 linhas
SELECT first_name, last_name, salary
  FROM employees
 WHERE department_id = 100
 ORDER BY salary DESC;
-- Greenberg 12000 · Faviet 9000 · Chen 8200 · Urman 7800 · Sciarra 7700 · Popp 6900


-- 12. Funcionários sem comissão e com salário > 10000                  -- 7 linhas
SELECT first_name, last_name, salary, commission_pct
  FROM employees
 WHERE commission_pct IS NULL
   AND salary > 10000;
-- Atenção: commission_pct = NULL devolve 0 linhas. Para NULL usa-se IS NULL.


-- 13. Cargo ST_CLERK ou SH_CLERK a ganhar menos de 3000                -- 20 linhas
SELECT first_name, last_name, job_id, salary
  FROM employees
 WHERE job_id IN ('ST_CLERK', 'SH_CLERK')
   AND salary < 3000;

-- O mesmo com OR: os parênteses são obrigatórios
SELECT first_name, last_name, job_id, salary
  FROM employees
 WHERE (job_id = 'ST_CLERK' OR job_id = 'SH_CLERK')
   AND salary < 3000;                                                  -- 20 linhas
-- Sem parênteses, o AND é avaliado primeiro e aparecem todos os ST_CLERK.


-- 14. Os 10 menores salários de quem não recebe comissão               -- 10 linhas
SELECT TOP 10 first_name, last_name, salary
  FROM employees
 WHERE commission_pct IS NULL
 ORDER BY salary;
-- Olson 2100 · Markle 2200 · Philtanker 2200 · Landry 2400 · Gee 2400
-- e cinco dos seis que ganham 2500.
-- Há 6 empatados com 2500 (posições 6 a 11). Com WITH TIES vêm todos:
SELECT TOP 10 WITH TIES first_name, last_name, salary
  FROM employees
 WHERE commission_pct IS NULL
 ORDER BY salary;                                                      -- 11 linhas
