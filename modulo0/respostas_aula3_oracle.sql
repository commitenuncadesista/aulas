-- =====================================================================
-- Aula 7 · Resolução dos exercícios da Aula 3 (SELECT básico) · ORACLE
-- Commit e nunca desista · @CommiteNuncaDesista · Carla Guerra
--
-- Tabelas: as do módulo 0 (POPULA_TABS_ORACLE.sql).
-- "-- n linhas" = resultado esperado com esses dados.
-- No FreeSQL: executa uma consulta de cada vez (Ctrl+Enter) ou tudo com
-- Run Script (F5).
-- =====================================================================


-- 1. Estrutura das tabelas USER_TABLES, USER_TAB_COLUMNS e SYSOBJECTS
DESC user_tables
DESC user_tab_columns
-- SYSOBJECTS não existe no Oracle: é do SQL Server.
-- O equivalente no Oracle é USER_OBJECTS:
DESC user_objects

-- Sem DESC: a estrutura também está no dicionário
SELECT column_name, data_type, data_length, nullable
  FROM all_tab_columns
 WHERE table_name = 'USER_TABLES'
 ORDER BY column_id;


-- 2. Nome das tabelas do seu esquema                                  -- 7 linhas
SELECT table_name
  FROM user_tables
 ORDER BY table_name;
-- No dicionário os nomes estão em MAIÚSCULAS: 'EMPLOYEES', não 'employees'.
-- Se já criaste outras tabelas no mesmo esquema (por exemplo, as da
-- biblioteca da Aula 5), elas também aparecem.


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
-- No Oracle o LIKE distingue maiúsculas: 'g%' devolve 0 linhas.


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
-- Primeiros: Steven King (17/06/1987), Jennifer Whalen, Neena Kochhar


-- 10. Nome, ID e ID do departamento, com outro cabeçalho nas colunas   -- 107 linhas
SELECT first_name || ' ' || last_name AS "Nome do funcionário",
       employee_id                    AS "ID do funcionário",
       department_id                  AS "ID do departamento"
  FROM employees;
-- Aspas duplas: o cabeçalho fica exatamente como está escrito
-- (com espaços, acentos e minúsculas). Sem aspas, fica em MAIÚSCULAS.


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
SELECT first_name, last_name, salary
  FROM employees
 WHERE commission_pct IS NULL
 ORDER BY salary
 FETCH FIRST 10 ROWS ONLY;                                             -- Oracle 12c ou superior
-- Olson 2100 · Markle 2200 · Philtanker 2200 · Landry 2400 · Gee 2400
-- e cinco dos seis que ganham 2500.
-- Há 6 empatados com 2500 (posições 6 a 11). Com WITH TIES vêm todos:
SELECT first_name, last_name, salary
  FROM employees
 WHERE commission_pct IS NULL
 ORDER BY salary
 FETCH FIRST 10 ROWS WITH TIES;                                        -- 11 linhas
