/* =====================================================================
   Commit e nunca desista · Dicionário de dados para desenvolvedores
   SQL SERVER · scripts do vídeo + respostas dos exercícios
   Antes: cria as tabelas do Módulo 0 (POPULA_TABS_SQLSERVER.sql)
   e liga-te à base de dados onde as criaste.
   ===================================================================== */

-- ---------------------------------------------------------------------
-- 1. O problema: onde está o salário?
-- ---------------------------------------------------------------------
SELECT table_name, column_name
  FROM INFORMATION_SCHEMA.COLUMNS
 WHERE column_name LIKE '%SALARY%'
 ORDER BY table_name, column_name;
-- 4 linhas: emp_details_view.salary, employees.salary, jobs.max_salary, jobs.min_salary
-- (a vista também aparece: o dicionário lista as colunas das tabelas E das vistas)

-- ---------------------------------------------------------------------
-- 2. Onde estou? Instância, base de dados, schema, utilizador
-- ---------------------------------------------------------------------
SELECT @@SERVERNAME   AS instancia,
       DB_NAME()      AS base_de_dados,
       SCHEMA_NAME()  AS schema_padrao,
       USER_NAME()    AS utilizador,
       region_name
  FROM regions
 WHERE region_id = 1;

-- As bases de dados da instância (a única vista que vê a instância toda)
SELECT name, create_date
  FROM sys.databases
 ORDER BY name;

-- ---------------------------------------------------------------------
-- 3. As duas portas do dicionário: INFORMATION_SCHEMA e sys.
-- ---------------------------------------------------------------------
-- 3.1 INFORMATION_SCHEMA (padrão ANSI)
SELECT table_schema, table_name, table_type
  FROM INFORMATION_SCHEMA.TABLES
 ORDER BY table_type, table_name;
-- 8 linhas: 7 BASE TABLE + 1 VIEW

-- 3.2 Vistas de catálogo sys. (as mais completas)
SELECT s.name AS schema_name, t.name AS table_name, t.create_date, t.modify_date
  FROM sys.tables  t
  JOIN sys.schemas s ON s.schema_id = t.schema_id
 ORDER BY t.name;
-- 7 linhas

-- ---------------------------------------------------------------------
-- 4. Tabelas e número de linhas
-- ---------------------------------------------------------------------
SELECT t.name AS table_name, SUM(p.rows) AS linhas
  FROM sys.tables t
  JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
 GROUP BY t.name
 ORDER BY t.name;
-- COUNTRIES 25, DEPARTMENTS 27, EMPLOYEES 107, JOB_HISTORY 10, JOBS 19, LOCATIONS 23, REGIONS 4

-- ---------------------------------------------------------------------
-- 5. Todos os objetos: sys.objects
-- ---------------------------------------------------------------------
SELECT type_desc, COUNT(*) AS total
  FROM sys.objects
 WHERE is_ms_shipped = 0
 GROUP BY type_desc
 ORDER BY type_desc;
-- CHECK_CONSTRAINT 2, FOREIGN_KEY_CONSTRAINT 10, PRIMARY_KEY_CONSTRAINT 7,
-- SEQUENCE_OBJECT 2, UNIQUE_CONSTRAINT 1, USER_TABLE 7, VIEW 1

-- Criados ou alterados nos últimos 7 dias
SELECT name, type_desc, create_date, modify_date
  FROM sys.objects
 WHERE is_ms_shipped = 0
   AND modify_date >= DATEADD(DAY, -7, GETDATE())
 ORDER BY modify_date DESC;

-- ---------------------------------------------------------------------
-- 6. Colunas de uma tabela
-- ---------------------------------------------------------------------
EXEC sp_help 'employees';            -- o "DESC" do SQL Server
EXEC sp_columns 'employees';

SELECT ordinal_position, column_name, data_type,
       character_maximum_length, numeric_precision, numeric_scale, is_nullable
  FROM INFORMATION_SCHEMA.COLUMNS
 WHERE table_name = 'employees'
 ORDER BY ordinal_position;
-- 11 colunas

-- O mesmo com sys.columns
SELECT c.column_id, c.name, TYPE_NAME(c.user_type_id) AS tipo,
       c.max_length, c.precision, c.scale, c.is_nullable, c.is_identity
  FROM sys.columns c
 WHERE c.object_id = OBJECT_ID('employees')
 ORDER BY c.column_id;

-- ---------------------------------------------------------------------
-- 7. Procurar colunas pelo nome: que tabelas têm DEPARTMENT_ID?
-- ---------------------------------------------------------------------
SELECT c.table_name
  FROM INFORMATION_SCHEMA.COLUMNS c
  JOIN INFORMATION_SCHEMA.TABLES  t
    ON t.table_schema = c.table_schema AND t.table_name = c.table_name
 WHERE c.column_name = 'department_id'
   AND t.table_type = 'BASE TABLE'
 ORDER BY c.table_name;
-- 3 linhas: departments, employees, job_history (sem o JOIN, a vista também entrava: 4)

-- ---------------------------------------------------------------------
-- 8. Restrições: PK, FK, UNIQUE, CHECK
-- ---------------------------------------------------------------------
SELECT table_name, constraint_name, constraint_type
  FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
 WHERE table_name = 'employees'
 ORDER BY constraint_type, constraint_name;
-- 6 linhas: CHECK emp_salary_min · FOREIGN KEY emp_dept_fk, emp_job_fk, emp_manager_fk
--           PRIMARY KEY emp_emp_id_pk · UNIQUE emp_email_uk

-- Que colunas formam cada restrição
SELECT constraint_name, column_name, ordinal_position
  FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
 WHERE table_name = 'job_history'
 ORDER BY constraint_name, ordinal_position;

-- O texto das CHECK
SELECT OBJECT_NAME(parent_object_id) AS table_name, name, definition
  FROM sys.check_constraints;
-- emp_salary_min ([salary]>(0)) · jhist_date_interval ([end_date]>[start_date])

-- ---------------------------------------------------------------------
-- 9. As FKs: quem aponta para quem (o mapa dos JOINs)
-- ---------------------------------------------------------------------
SELECT OBJECT_NAME(fk.parent_object_id)                         AS tabela,
       COL_NAME(fc.parent_object_id, fc.parent_column_id)       AS coluna,
       OBJECT_NAME(fk.referenced_object_id)                     AS tabela_pai,
       COL_NAME(fc.referenced_object_id, fc.referenced_column_id) AS coluna_pai,
       fk.name                                                  AS fk
  FROM sys.foreign_keys        fk
  JOIN sys.foreign_key_columns fc ON fc.constraint_object_id = fk.object_id
 ORDER BY tabela, coluna;
-- 10 linhas

-- ---------------------------------------------------------------------
-- 10. Índices: a coluna do meu WHERE tem índice?
-- ---------------------------------------------------------------------
SELECT OBJECT_NAME(i.object_id) AS tabela, i.name AS indice, i.type_desc,
       i.is_unique, i.is_primary_key, c.name AS coluna
  FROM sys.indexes       i
  JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
  JOIN sys.columns       c  ON c.object_id = ic.object_id AND c.column_id = ic.column_id
 WHERE OBJECT_NAME(i.object_id) = 'employees'
 ORDER BY i.name, ic.key_ordinal;
-- 2 linhas: emp_email_uk (email) e emp_emp_id_pk (employee_id)

EXEC sp_helpindex 'employees';

-- ---------------------------------------------------------------------
-- 11. Vistas, código e sequências
-- ---------------------------------------------------------------------
SELECT name, create_date FROM sys.views;
SELECT OBJECT_DEFINITION(OBJECT_ID('emp_details_view')) AS texto;
EXEC sp_helptext 'emp_details_view';

-- O código de vistas, procedures, functions e triggers
SELECT OBJECT_NAME(object_id) AS objeto, definition
  FROM sys.sql_modules;

SELECT name, start_value, increment, current_value
  FROM sys.sequences;
-- 2 linhas: departments_seq, employees_seq
-- (as LOCATIONS usam IDENTITY)
SELECT OBJECT_NAME(ic.object_id) AS tabela, ic.name AS coluna,
       ic.seed_value, ic.increment_value, ic.last_value
  FROM sys.identity_columns ic
  JOIN sys.tables t ON t.object_id = ic.object_id;
-- 1 linha: locations.location_id, começa em 1000, de 100 em 100, último 3200

-- ---------------------------------------------------------------------
-- 12. Comentários (descrições) de tabelas e colunas
-- ---------------------------------------------------------------------
-- Se correres duas vezes: Msg 15233 (a propriedade já existe). Para mudar: sp_updateextendedproperty
EXEC sp_addextendedproperty
     @name = N'MS_Description', @value = N'Funcionários da empresa',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'TABLE',  @level1name = N'employees';

SELECT OBJECT_NAME(major_id) AS tabela, name, value
  FROM sys.extended_properties
 WHERE class = 1 AND minor_id = 0;

-- ---------------------------------------------------------------------
-- 13. O que posso fazer? As minhas permissões
-- ---------------------------------------------------------------------
SELECT permission_name
  FROM fn_my_permissions('employees', 'OBJECT')
 WHERE subentity_name = '';          -- sem esta linha vem uma linha por coluna

SELECT permission_name
  FROM fn_my_permissions(NULL, 'DATABASE');

-- ---------------------------------------------------------------------
-- 14. O que fica para o DBA: as DMVs (estado em tempo real)
-- ---------------------------------------------------------------------
SELECT session_id, login_name, status, program_name
  FROM sys.dm_exec_sessions
 WHERE is_user_process = 1;   -- precisa de VIEW SERVER STATE para ver as outras sessões


/* =====================================================================
   RESPOSTAS DOS EXERCÍCIOS
   ===================================================================== */

-- 1. Liste as tabelas e vistas do seu schema, com o tipo
SELECT table_name, table_type
  FROM INFORMATION_SCHEMA.TABLES
 ORDER BY table_name;
-- 8 linhas

-- 2. Quantas colunas tem cada tabela?
SELECT table_name, COUNT(*) AS colunas
  FROM INFORMATION_SCHEMA.COLUMNS
 WHERE table_name IN (SELECT table_name FROM INFORMATION_SCHEMA.TABLES WHERE table_type = 'BASE TABLE')
 GROUP BY table_name
 ORDER BY table_name;
-- COUNTRIES 3, DEPARTMENTS 4, EMPLOYEES 11, JOB_HISTORY 5, JOBS 4, LOCATIONS 6, REGIONS 2

-- 3. Colunas de EMPLOYEES que aceitam NULL
SELECT column_name
  FROM INFORMATION_SCHEMA.COLUMNS
 WHERE table_name = 'employees' AND is_nullable = 'YES'
 ORDER BY ordinal_position;
-- 6: FIRST_NAME, PHONE_NUMBER, SALARY, COMMISSION_PCT, MANAGER_ID, DEPARTMENT_ID

-- 4. Todas as colunas de datas do schema
SELECT table_name, column_name, data_type
  FROM INFORMATION_SCHEMA.COLUMNS
 WHERE data_type IN ('date', 'datetime', 'datetime2')
 ORDER BY table_name, column_name;
-- 3: EMPLOYEES.HIRE_DATE, JOB_HISTORY.END_DATE, JOB_HISTORY.START_DATE

-- 5. A chave primária de JOB_HISTORY e as suas colunas
SELECT k.constraint_name, k.column_name, k.ordinal_position
  FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS c
  JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE  k ON k.constraint_name = c.constraint_name
 WHERE c.table_name = 'job_history' AND c.constraint_type = 'PRIMARY KEY'
 ORDER BY k.ordinal_position;
-- jhist_emp_id_st_date_pk: EMPLOYEE_ID, START_DATE

-- 6. As tabelas que apontam (FK) para EMPLOYEES
SELECT OBJECT_NAME(parent_object_id) AS tabela, name AS fk
  FROM sys.foreign_keys
 WHERE referenced_object_id = OBJECT_ID('employees')
 ORDER BY tabela;
-- 3: DEPARTMENTS (dept_mgr_fk), EMPLOYEES (emp_manager_fk), JOB_HISTORY (jhist_emp_fk)

-- 7. As FKs que saem de EMPLOYEES e para onde apontam
SELECT name AS fk, OBJECT_NAME(referenced_object_id) AS tabela_pai
  FROM sys.foreign_keys
 WHERE parent_object_id = OBJECT_ID('employees')
 ORDER BY name;
-- 3: emp_dept_fk DEPARTMENTS, emp_job_fk JOBS, emp_manager_fk EMPLOYEES

-- 8. Quantos objetos há de cada tipo
SELECT type_desc, COUNT(*) AS total
  FROM sys.objects
 WHERE is_ms_shipped = 0
 GROUP BY type_desc
 ORDER BY type_desc;

-- 9. O texto da vista EMP_DETAILS_VIEW
EXEC sp_helptext 'emp_details_view';

-- 10. As tabelas que têm a coluna MANAGER_ID
SELECT c.table_name
  FROM INFORMATION_SCHEMA.COLUMNS c
  JOIN INFORMATION_SCHEMA.TABLES  t ON t.table_name = c.table_name AND t.table_schema = c.table_schema
 WHERE c.column_name = 'manager_id' AND t.table_type = 'BASE TABLE';
-- 2: DEPARTMENTS, EMPLOYEES
