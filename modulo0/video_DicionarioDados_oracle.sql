/* =====================================================================
   Commit e nunca desista · Dicionário de dados para desenvolvedores
   ORACLE · scripts do vídeo + respostas dos exercícios
   Antes: cria as tabelas do Módulo 0 (POPULA_TABS_ORACLE.sql)
   no utilizador com que te ligas (ou no FreeSQL).
   Atenção: o Oracle guarda os nomes em MAIÚSCULAS no dicionário.
   ===================================================================== */

-- ---------------------------------------------------------------------
-- 1. O problema: onde está o salário?
-- ---------------------------------------------------------------------
SELECT table_name, column_name
  FROM user_tab_columns
 WHERE column_name LIKE '%SALARY%'
 ORDER BY table_name, column_name;
-- 4 linhas: EMP_DETAILS_VIEW.SALARY, EMPLOYEES.SALARY, JOBS.MAX_SALARY, JOBS.MIN_SALARY
-- (a vista também aparece: o dicionário lista as colunas das tabelas E das vistas)

-- Em minúsculas não encontra nada:
SELECT table_name, column_name
  FROM user_tab_columns
 WHERE column_name LIKE '%salary%';
-- 0 linhas

-- ---------------------------------------------------------------------
-- 2. Quem sou eu? O meu utilizador (= o meu schema)
-- ---------------------------------------------------------------------
SELECT username, default_tablespace, created
  FROM user_users;

-- O índice do dicionário: que vistas existem?
SELECT table_name, comments
  FROM dictionary
 WHERE table_name LIKE 'USER%'
 ORDER BY table_name;

SELECT table_name, comments
  FROM dictionary
 WHERE table_name LIKE '%CONS%';

-- ---------------------------------------------------------------------
-- 3. USER_ x ALL_ x DBA_ : a mesma pergunta, três alcances
-- ---------------------------------------------------------------------
-- 3.1 USER_: só o que é meu (não tem a coluna OWNER)
SELECT table_name
  FROM user_tables
 ORDER BY table_name;
-- 7 linhas

-- 3.2 ALL_: o que é meu + o que me deram permissão para ver (tem OWNER)
SELECT owner, COUNT(*) AS tabelas
  FROM all_tables
 GROUP BY owner
 ORDER BY owner;
-- aparecem vários donos: o teu utilizador, SYS, SYSTEM, ... depende da base de dados

SELECT owner, table_name
  FROM all_tables
 WHERE owner = USER          -- USER = o utilizador com que estou ligado
 ORDER BY table_name;
-- 7 linhas: igual a USER_TABLES

-- 3.3 DBA_: tudo, de todos. Só com privilégios de DBA
SELECT owner, table_name
  FROM dba_tables
 WHERE table_name = 'EMPLOYEES';
-- sem privilégios: ORA-00942: table or view does not exist

-- ---------------------------------------------------------------------
-- 4. Tabelas: USER_TABLES
-- ---------------------------------------------------------------------
SELECT table_name, tablespace_name, num_rows, last_analyzed
  FROM user_tables
 ORDER BY table_name;
-- NUM_ROWS é uma ESTIMATIVA: vem das estatísticas (LAST_ANALYZED).
-- Pode estar vazio ou desatualizado. Para o número certo: SELECT COUNT(*).

-- ---------------------------------------------------------------------
-- 5. Todos os objetos: USER_OBJECTS / ALL_OBJECTS
-- ---------------------------------------------------------------------
SELECT object_type, COUNT(*) AS total
  FROM user_objects
 GROUP BY object_type
 ORDER BY object_type;
-- INDEX 8, SEQUENCE 3, TABLE 7, VIEW 1

SELECT object_name, object_type, status, created, last_ddl_time
  FROM user_objects
 ORDER BY object_type, object_name;

-- Objetos inválidos (ex.: uma vista que aponta para uma coluna que já não existe)
SELECT object_name, object_type
  FROM user_objects
 WHERE status = 'INVALID';

-- Criados ou alterados nos últimos 7 dias
SELECT object_name, object_type, last_ddl_time
  FROM user_objects
 WHERE last_ddl_time >= SYSDATE - 7
 ORDER BY last_ddl_time DESC;

-- Onde está uma tabela de outro utilizador a que tenho acesso?
SELECT owner, object_name, object_type
  FROM all_objects
 WHERE object_name = 'EMPLOYEES';

-- ---------------------------------------------------------------------
-- 6. Colunas de uma tabela
-- ---------------------------------------------------------------------
DESC employees

SELECT column_id, column_name, data_type, data_length,
       data_precision, data_scale, nullable
  FROM user_tab_columns
 WHERE table_name = 'EMPLOYEES'
 ORDER BY column_id;
-- 11 colunas

-- ---------------------------------------------------------------------
-- 7. Procurar colunas pelo nome: que tabelas têm DEPARTMENT_ID?
-- ---------------------------------------------------------------------
SELECT c.table_name
  FROM user_tab_columns c
  JOIN user_tables      t ON t.table_name = c.table_name
 WHERE c.column_name = 'DEPARTMENT_ID'
 ORDER BY c.table_name;
-- 3 linhas: DEPARTMENTS, EMPLOYEES, JOB_HISTORY (sem o JOIN, a vista também entrava: 4)

-- ---------------------------------------------------------------------
-- 8. Restrições: USER_CONSTRAINTS e USER_CONS_COLUMNS
--    P = PRIMARY KEY · R = FOREIGN KEY · U = UNIQUE · C = CHECK (e NOT NULL)
-- ---------------------------------------------------------------------
SELECT constraint_name, constraint_type, search_condition, status
  FROM user_constraints
 WHERE table_name = 'EMPLOYEES'
 ORDER BY constraint_type, constraint_name;
-- 10 linhas: 5 C (4 NOT NULL + emp_salary_min), 1 P, 3 R, 1 U

-- Que colunas formam cada restrição
SELECT constraint_name, column_name, position
  FROM user_cons_columns
 WHERE table_name = 'JOB_HISTORY'
 ORDER BY constraint_name, position;

-- ---------------------------------------------------------------------
-- 9. As FKs: quem aponta para quem (o mapa dos JOINs)
-- ---------------------------------------------------------------------
SELECT fk.table_name      AS tabela,
       cf.column_name     AS coluna,
       pk.table_name      AS tabela_pai,
       cp.column_name     AS coluna_pai,
       fk.constraint_name AS fk
  FROM user_constraints  fk
  JOIN user_cons_columns cf ON cf.constraint_name = fk.constraint_name
  JOIN user_constraints  pk ON pk.constraint_name = fk.r_constraint_name
  JOIN user_cons_columns cp ON cp.constraint_name = pk.constraint_name
                           AND cp.position        = cf.position
 WHERE fk.constraint_type = 'R'
 ORDER BY tabela, coluna;
-- 10 linhas

-- ---------------------------------------------------------------------
-- 10. Índices: a coluna do meu WHERE tem índice?
-- ---------------------------------------------------------------------
SELECT i.index_name, i.uniqueness, c.column_name, c.column_position
  FROM user_indexes     i
  JOIN user_ind_columns c ON c.index_name = i.index_name
 WHERE i.table_name = 'EMPLOYEES'
 ORDER BY i.index_name, c.column_position;
-- 2 linhas: EMP_EMAIL_UK (EMAIL) e EMP_EMP_ID_PK (EMPLOYEE_ID)

-- ---------------------------------------------------------------------
-- 11. Vistas, código e sequências
-- ---------------------------------------------------------------------
SELECT view_name, text
  FROM user_views;

-- O código de procedures, functions, packages e triggers (Módulo 1)
SELECT name, type, line, text
  FROM user_source
 ORDER BY name, type, line;

SELECT sequence_name, min_value, increment_by, last_number
  FROM user_sequences;
-- 3 linhas: DEPARTMENTS_SEQ, EMPLOYEES_SEQ, LOCATIONS_SEQ

-- ---------------------------------------------------------------------
-- 12. Comentários de tabelas e colunas
-- ---------------------------------------------------------------------
COMMENT ON TABLE employees IS 'Funcionários da empresa';
COMMENT ON COLUMN employees.salary IS 'Salário mensal';

SELECT table_name, comments
  FROM user_tab_comments
 WHERE comments IS NOT NULL;

SELECT table_name, column_name, comments
  FROM user_col_comments
 WHERE comments IS NOT NULL;

-- ---------------------------------------------------------------------
-- 13. O que posso fazer? Os meus privilégios
-- ---------------------------------------------------------------------
SELECT privilege
  FROM session_privs
 ORDER BY privilege;

-- Permissões que dei ou recebi em tabelas
SELECT grantee, owner, table_name, privilege
  FROM user_tab_privs;

-- ---------------------------------------------------------------------
-- 14. O que fica para o DBA: V$ (estado em tempo real)
-- ---------------------------------------------------------------------
SELECT sid, username, status, program
  FROM v$session
 WHERE username IS NOT NULL;   -- sem privilégios: ORA-00942


/* =====================================================================
   RESPOSTAS DOS EXERCÍCIOS
   ===================================================================== */

-- 1. Liste as tabelas e vistas do seu schema, com o tipo
SELECT object_name, object_type
  FROM user_objects
 WHERE object_type IN ('TABLE', 'VIEW')
 ORDER BY object_name;
-- 8 linhas

-- 2. Quantas colunas tem cada tabela?
SELECT c.table_name, COUNT(*) AS colunas
  FROM user_tab_columns c
  JOIN user_tables      t ON t.table_name = c.table_name
 GROUP BY c.table_name
 ORDER BY c.table_name;
-- COUNTRIES 3, DEPARTMENTS 4, EMPLOYEES 11, JOBS 4, JOB_HISTORY 5, LOCATIONS 6, REGIONS 2

-- 3. Colunas de EMPLOYEES que aceitam NULL
SELECT column_name
  FROM user_tab_columns
 WHERE table_name = 'EMPLOYEES' AND nullable = 'Y'
 ORDER BY column_id;
-- 6: FIRST_NAME, PHONE_NUMBER, SALARY, COMMISSION_PCT, MANAGER_ID, DEPARTMENT_ID

-- 4. Todas as colunas de datas do schema
SELECT table_name, column_name, data_type
  FROM user_tab_columns
 WHERE data_type IN ('DATE', 'TIMESTAMP')
 ORDER BY table_name, column_name;
-- 3: EMPLOYEES.HIRE_DATE, JOB_HISTORY.END_DATE, JOB_HISTORY.START_DATE

-- 5. A chave primária de JOB_HISTORY e as suas colunas
SELECT c.constraint_name, cc.column_name, cc.position
  FROM user_constraints  c
  JOIN user_cons_columns cc ON cc.constraint_name = c.constraint_name
 WHERE c.table_name = 'JOB_HISTORY' AND c.constraint_type = 'P'
 ORDER BY cc.position;
-- JHIST_EMP_ID_ST_DATE_PK: EMPLOYEE_ID, START_DATE

-- 6. As tabelas que apontam (FK) para EMPLOYEES
SELECT fk.table_name, fk.constraint_name
  FROM user_constraints fk
  JOIN user_constraints pk ON pk.constraint_name = fk.r_constraint_name
 WHERE fk.constraint_type = 'R' AND pk.table_name = 'EMPLOYEES'
 ORDER BY fk.table_name;
-- 3: DEPARTMENTS (DEPT_MGR_FK), EMPLOYEES (EMP_MANAGER_FK), JOB_HISTORY (JHIST_EMP_FK)

-- 7. As FKs que saem de EMPLOYEES e para onde apontam
SELECT fk.constraint_name, pk.table_name AS tabela_pai
  FROM user_constraints fk
  JOIN user_constraints pk ON pk.constraint_name = fk.r_constraint_name
 WHERE fk.constraint_type = 'R' AND fk.table_name = 'EMPLOYEES'
 ORDER BY fk.constraint_name;
-- 3: EMP_DEPT_FK DEPARTMENTS, EMP_JOB_FK JOBS, EMP_MANAGER_FK EMPLOYEES

-- 8. Quantos objetos há de cada tipo
SELECT object_type, COUNT(*) AS total
  FROM user_objects
 GROUP BY object_type
 ORDER BY object_type;
-- INDEX 8, SEQUENCE 3, TABLE 7, VIEW 1

-- 9. O texto da vista EMP_DETAILS_VIEW
SELECT text
  FROM user_views
 WHERE view_name = 'EMP_DETAILS_VIEW';

-- 10. As tabelas que têm a coluna MANAGER_ID
SELECT c.table_name
  FROM user_tab_columns c
  JOIN user_tables      t ON t.table_name = c.table_name
 WHERE c.column_name = 'MANAGER_ID';
-- 2: DEPARTMENTS, EMPLOYEES
