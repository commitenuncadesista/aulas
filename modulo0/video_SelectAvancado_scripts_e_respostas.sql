/* =====================================================================
   Vídeo · SELECT avançado
   Commit e nunca desista · @CommiteNuncaDesista · Carla Guerra

    1/6. Scripts usados no vídeo
    7.   EXERCÍCIOS: Resultado dos exercícios
===================================================================== */


/* ---------------------------------------------------------------------
   1. GROUP BY e HAVING
   --------------------------------------------------------------------- */

-- 1.1 Uma linha por departamento                                     -- 12 grupos (11 + NULL)
SELECT department_id, COUNT(*) AS funcionarios, SUM(salary) AS total_salarios
  FROM employees
 GROUP BY department_id
 ORDER BY department_id;

-- 1.2 A regra de ouro: isto dá ERRO (last_name não está no GROUP BY)
-- SELECT department_id, last_name, COUNT(*) FROM employees GROUP BY department_id;
--   Oracle:     ORA-00979: not a GROUP BY expression
--   SQL Server: Msg 8120 ... is invalid in the select list ...

-- 1.3 Agrupar por várias colunas                                      -- 5 grupos
SELECT department_id, job_id, COUNT(*) AS funcionarios
  FROM employees
 WHERE department_id IN (50, 80)
 GROUP BY department_id, job_id
 ORDER BY department_id, job_id;

-- 1.4 HAVING: filtrar grupos                                          -- 4: 30, 50, 80, 100
SELECT department_id, COUNT(*) AS funcionarios
  FROM employees
 GROUP BY department_id
HAVING COUNT(*) > 5
 ORDER BY department_id;

-- WHERE (linhas) + HAVING (grupos)                                    -- 7 grupos
SELECT department_id, COUNT(*) AS funcionarios, ROUND(AVG(salary), 2) AS media
  FROM employees
 WHERE salary > 5000
 GROUP BY department_id
HAVING AVG(salary) > 8000
 ORDER BY department_id;

-- Cargos com média acima de 10000                                     -- 7 cargos
SELECT job_id, ROUND(AVG(salary), 2) AS media
  FROM employees
 GROUP BY job_id
HAVING AVG(salary) > 10000
 ORDER BY media DESC;


/* ---------------------------------------------------------------------
   2. FUNÇÕES DE GRUPO
   --------------------------------------------------------------------- */

-- 2.0 COUNT: linhas, valores e valores diferentes
SELECT COUNT(*)                      AS linhas,              -- 107
       COUNT(commission_pct)         AS com_comissao,        -- 35
       COUNT(department_id)          AS com_departamento,    -- 106
       COUNT(DISTINCT department_id) AS departamentos,       -- 11
       COUNT(DISTINCT job_id)        AS cargos               -- 19
  FROM employees;

-- SUM, AVG, MIN, MAX (também com datas e texto)
SELECT SUM(salary)            AS soma,         -- 691400
       ROUND(AVG(salary), 2)  AS media,        -- 6461.68
       MIN(salary)            AS minimo,       -- 2100
       MAX(salary)            AS maximo,       -- 24000
       MIN(hire_date)         AS primeiro,     -- 1987-06-17
       MAX(hire_date)         AS ultimo,       -- 2000-04-21
       MIN(last_name)         AS a,            -- Abel
       MAX(last_name)         AS z             -- Zlotkey
  FROM employees;

-- Departamento 80 (Sales)                     -- 34 · 304500 · 8955.88 · 6100 · 14000
SELECT COUNT(*), SUM(salary), ROUND(AVG(salary), 2), MIN(salary), MAX(salary)
  FROM employees
 WHERE department_id = 80;

-- 2.1 As funções de grupo ignoram o NULL
SELECT ROUND(AVG(commission_pct), 4)          AS media_so_quem_tem,   -- 0.2229
       ROUND(AVG(NVL(commission_pct, 0)), 4)  AS media_todos          -- 0.0729
  FROM employees;                                                     -- Oracle
-- SELECT ROUND(AVG(commission_pct), 4), ROUND(AVG(ISNULL(commission_pct, 0)), 4)
--   FROM employees;                                                  -- SQL Server

-- 2.2 Juntar os nomes de cada grupo num texto
SELECT department_id,
       LISTAGG(last_name, ', ') WITHIN GROUP (ORDER BY last_name) AS nomes
  FROM employees
 WHERE department_id IN (10, 20, 60, 90)
 GROUP BY department_id;                                              -- Oracle
-- SELECT department_id,
--        STRING_AGG(last_name, ', ') WITHIN GROUP (ORDER BY last_name) AS nomes
--   FROM employees
--  WHERE department_id IN (10, 20, 60, 90)
--  GROUP BY department_id;                                           -- SQL Server
-- 60 → Austin, Ernst, Hunold, Lorentz, Pataballa

-- 2.3 Funções de grupo encaixadas
SELECT MAX(AVG(salary)) FROM employees GROUP BY department_id;        -- Oracle: 19333.33
-- No SQL Server dá Msg 130. Alternativa nas duas bases de dados (secção 5):
-- SELECT MAX(media) FROM (SELECT AVG(salary) AS media FROM employees GROUP BY department_id) x;


/* ---------------------------------------------------------------------
   3. JOINs
   --------------------------------------------------------------------- */

-- 3.2 INNER JOIN                                                      -- 106 (a Kimberely fica de fora)
SELECT e.first_name, e.last_name, d.department_name
  FROM employees e
 INNER JOIN departments d ON e.department_id = d.department_id;
-- Oracle: "FROM employees AS e" dá ORA-00933. No SQL Server o AS é permitido.

-- 3.3 OUTER JOINs
SELECT e.first_name, e.last_name, d.department_name
  FROM employees e
  LEFT JOIN departments d ON e.department_id = d.department_id;       -- 107

SELECT e.last_name, d.department_name
  FROM employees e
 RIGHT JOIN departments d ON e.department_id = d.department_id;       -- 122

SELECT e.last_name, d.department_name
  FROM employees e
  FULL OUTER JOIN departments d ON e.department_id = d.department_id; -- 123

SELECT COUNT(*) FROM employees CROSS JOIN departments;                -- 2889 = 107 x 27

-- Departamentos sem funcionários                                      -- 16
SELECT d.department_id, d.department_name
  FROM departments d
  LEFT JOIN employees e ON e.department_id = d.department_id
 WHERE e.employee_id IS NULL;

-- Sintaxe antiga do Oracle (só para reconhecer em código antigo)
SELECT e.last_name, d.department_name
  FROM employees e, departments d
 WHERE e.department_id = d.department_id(+);                          -- Oracle: = LEFT JOIN, 107

-- 3.4 Self join: funcionário e chefe                                  -- 106
SELECT e.last_name AS funcionario, m.last_name AS chefe
  FROM employees e
  JOIN employees m ON e.manager_id = m.employee_id;

-- 3.5 Vários JOINs: do funcionário ao país                            -- 106
SELECT e.last_name, d.department_name, l.city, c.country_name
  FROM employees e
  JOIN departments d ON e.department_id = d.department_id
  JOIN locations   l ON d.location_id   = l.location_id
  JOIN countries   c ON l.country_id    = c.country_id;

-- 3.6 JOIN + GROUP BY                                                 -- 11 departamentos
SELECT d.department_name, COUNT(*) AS funcionarios, ROUND(AVG(e.salary), 2) AS media
  FROM employees e
  JOIN departments d ON e.department_id = d.department_id
 GROUP BY d.department_name
 ORDER BY funcionarios DESC;

-- 3.7 Só Oracle: USING (no SQL Server dá Msg 321)
SELECT last_name, department_name
  FROM employees
  JOIN departments USING (department_id);


/* ---------------------------------------------------------------------
   4. SUBCONSULTAS
   --------------------------------------------------------------------- */

-- 4.1 De uma linha
SELECT first_name, last_name, salary
  FROM employees
 WHERE salary > (SELECT AVG(salary) FROM employees);                  -- 51

SELECT first_name, last_name, salary
  FROM employees
 WHERE salary = (SELECT MIN(salary) FROM employees);                  -- TJ Olson, 2100

SELECT first_name, last_name, hire_date
  FROM employees
 WHERE hire_date < (SELECT hire_date FROM employees WHERE last_name = 'Hunold');   -- 3

-- Erro: a subconsulta devolve 2 linhas (há dois King)
-- SELECT last_name FROM employees WHERE salary = (SELECT salary FROM employees WHERE last_name = 'King');
--   Oracle: ORA-01427 · SQL Server: Msg 512

-- 4.2 De várias linhas: IN, ALL, ANY
SELECT last_name
  FROM employees
 WHERE department_id IN (SELECT department_id FROM departments WHERE location_id = 1700);   -- 18

SELECT last_name, salary
  FROM employees
 WHERE salary > ALL (SELECT salary FROM employees WHERE department_id = 60);   -- 23

SELECT last_name, salary
  FROM employees
 WHERE salary > ANY (SELECT salary FROM employees WHERE department_id = 60);   -- 61

-- 4.3 A armadilha do NOT IN com NULL
SELECT department_name
  FROM departments
 WHERE department_id NOT IN (SELECT department_id FROM employees);    -- 0 !!

SELECT department_name
  FROM departments
 WHERE department_id NOT IN (SELECT department_id FROM employees
                              WHERE department_id IS NOT NULL);       -- 16

-- 4.4 EXISTS / NOT EXISTS
SELECT d.department_id, d.department_name
  FROM departments d
 WHERE NOT EXISTS (SELECT 1 FROM employees e WHERE e.department_id = d.department_id);   -- 16

SELECT d.department_id, d.department_name
  FROM departments d
 WHERE EXISTS (SELECT 1 FROM employees e WHERE e.department_id = d.department_id);       -- 11

-- 4.5 Correlacionada: acima da média do SEU departamento              -- 38
SELECT e.last_name, e.department_id, e.salary
  FROM employees e
 WHERE e.salary > (SELECT AVG(x.salary) FROM employees x
                    WHERE x.department_id = e.department_id);

-- 4.6 Escalar no SELECT
SELECT d.department_id, d.department_name,
       (SELECT COUNT(*) FROM employees e WHERE e.department_id = d.department_id) AS funcionarios
  FROM departments d
 ORDER BY d.department_id;          -- 10 → 1 · 50 → 45 · 60 → 5 · 120 → 0 ...

-- 4.7 No HAVING: departamentos acima da média da empresa              -- 8 grupos (com o NULL)
SELECT department_id, ROUND(AVG(salary), 2) AS media
  FROM employees
 GROUP BY department_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees);


/* ---------------------------------------------------------------------
   5. SUBCONSULTAS INLINE (no FROM)
   --------------------------------------------------------------------- */

-- 5.0 Média por departamento como "tabela"                            -- Executive, Accounting
SELECT d.department_name, ROUND(x.media, 2) AS media
  FROM (SELECT department_id, AVG(salary) AS media
          FROM employees
         GROUP BY department_id) x                 -- no SQL Server o alias "x" é obrigatório
  JOIN departments d ON d.department_id = x.department_id
 WHERE x.media > 10000
 ORDER BY x.media DESC;

-- 5.1 MAX(AVG()) que funciona nas duas bases de dados                        -- 19333.33
SELECT MAX(media)
  FROM (SELECT AVG(salary) AS media FROM employees GROUP BY department_id) x;

-- 5.2 Cada funcionário contra a média do departamento                 -- 38
SELECT e.last_name, e.salary, ROUND(x.media, 2) AS media_departamento
  FROM employees e
  JOIN (SELECT department_id, AVG(salary) AS media
          FROM employees
         GROUP BY department_id) x
    ON e.department_id = x.department_id
 WHERE e.salary > x.media;

-- 5.3 Top-N: os 3 maiores salários
SELECT *
  FROM (SELECT last_name, salary FROM employees ORDER BY salary DESC)
 WHERE ROWNUM <= 3;                                                   -- Oracle clássico
SELECT last_name, salary
  FROM employees
 ORDER BY salary DESC
 FETCH FIRST 3 ROWS ONLY;                                             -- Oracle 12c+
-- SELECT TOP 3 last_name, salary FROM employees ORDER BY salary DESC; -- SQL Server
-- No SQL Server, ORDER BY dentro de uma subconsulta só com TOP/OFFSET (senão Msg 1033)

-- 5.4 WITH (CTE)                                                      -- 38
WITH media_dep AS (
  SELECT department_id, AVG(salary) AS media
    FROM employees
   GROUP BY department_id
)
SELECT e.last_name, e.salary, ROUND(m.media, 2) AS media
  FROM employees e
  JOIN media_dep m ON e.department_id = m.department_id
 WHERE e.salary > m.media;


/* ---------------------------------------------------------------------
   7. EXERCÍCIOS: respostas
   --------------------------------------------------------------------- */

-- 1. Funcionários admitidos antes do seu gerente (self join)   -- 30 linhas (1.ª: Whalen 1987-09-17 · Kochhar 1989-09-21)
--    Os aliases com espaço vão entre aspas duplas: funciona no Oracle e no SQL Server.
SELECT e.last_name AS "Employee", e.hire_date AS "Emp Hired",
       m.last_name AS "Manager",  m.hire_date AS "Mgr Hired"
  FROM employees e
  JOIN employees m ON e.manager_id = m.employee_id
 WHERE e.hire_date < m.hire_date;

-- 2. Média dos salários por departamento   -- 12 linhas: 11 departamentos + 1 linha NULL (a Kimberely não tem departamento) · 90 = 19333,33
--    No script das aulas o salary é NUMERIC, por isso o AVG já devolve decimais nas duas bases de dados.
SELECT department_id, ROUND(AVG(salary), 2) AS media_salarial
  FROM employees
 GROUP BY department_id
 ORDER BY department_id;

-- 3. Funcionários por cargo (título)   -- Sales Representative 30 · Shipping Clerk 20 · Stock Clerk 20 ...
SELECT j.job_title, COUNT(*) AS funcionarios
  FROM employees e
  JOIN jobs j ON e.job_id = j.job_id
 GROUP BY j.job_title
 ORDER BY funcionarios DESC;

-- 4. Departamentos com média acima de 9000   -- Executive · Accounting · Public Relations · Marketing
SELECT d.department_name, ROUND(AVG(e.salary), 2) AS media
  FROM employees e
  JOIN departments d ON e.department_id = d.department_id
 GROUP BY d.department_name
HAVING AVG(e.salary) > 9000
 ORDER BY media DESC;

-- 5. Funcionários por país   -- EUA 68 · Reino Unido 35 · Canadá 2 · Alemanha 1
SELECT c.country_name, COUNT(*) AS funcionarios
  FROM employees e
  JOIN departments d ON e.department_id = d.department_id
  JOIN locations   l ON d.location_id   = l.location_id
  JOIN countries   c ON l.country_id    = c.country_id
 GROUP BY c.country_name
 ORDER BY funcionarios DESC;

-- 6. Quem ganha o máximo do seu cargo   -- Faviet (9000)
SELECT e.last_name, e.salary, j.max_salary
  FROM employees e
  JOIN jobs j ON e.job_id = j.job_id
 WHERE e.salary = j.max_salary;

-- 7. Chefes e não chefes   -- 18 chefes · 89 não chefes
SELECT COUNT(*) FROM employees WHERE employee_id IN (SELECT manager_id FROM employees);   -- 18
SELECT COUNT(*) FROM employees
 WHERE employee_id NOT IN (SELECT manager_id FROM employees WHERE manager_id IS NOT NULL); -- 89
-- Sem o "IS NOT NULL" dá 0: o manager_id do King é NULL!

-- 8. O mais antigo de cada departamento   -- 12 linhas (no 110 há empate: Higgins e Gietz)
SELECT e.department_id, e.last_name, e.hire_date
  FROM employees e
  JOIN (SELECT department_id, MIN(hire_date) AS primeira
          FROM employees
         GROUP BY department_id) x
    ON e.department_id = x.department_id
   AND e.hire_date = x.primeira
 ORDER BY e.department_id;

-- 9. Quem ganha menos do que a média do seu departamento (subconsulta correlacionada)   -- 65 linhas
--    É o contrário do exemplo da aula (> média = 38). 38 + 65 = 103: faltam 4 = os 3 que estão sozinhos no departamento
--    (ganham exatamente a média: 10, 40 e 70) + a Kimberely (department_id NULL, a comparação nunca é verdadeira).
SELECT e.last_name, e.department_id, e.salary
  FROM employees e
 WHERE e.salary < (SELECT AVG(x.salary)
                     FROM employees x
                    WHERE x.department_id = e.department_id)
 ORDER BY e.department_id, e.salary;


-- 10. Funcionários com departamento e cidade, incluindo quem não tem departamento   -- 107 linhas
--     LEFT JOIN nas duas ligações: a Kimberely (sem departamento) aparece com department_name e city a NULL.
--     Com JOIN normal dava 106: ela desaparecia.
SELECT e.last_name, d.department_name, l.city
  FROM employees e
  LEFT JOIN departments d ON d.department_id = e.department_id
  LEFT JOIN locations   l ON l.location_id   = d.location_id
 ORDER BY d.department_name, e.last_name;

-- 11. Departamentos sem nenhum funcionário (LEFT JOIN + IS NULL)   -- 16 departamentos (27 no total, só 11 têm funcionários)
SELECT d.department_id, d.department_name
  FROM departments d
  LEFT JOIN employees e ON e.department_id = d.department_id
 WHERE e.employee_id IS NULL
 ORDER BY d.department_id;

-- 12. Funcionários por região (5 tabelas)   -- Americas 70 · Europe 36  (= os países do exercício 5: 68 + 2 e 35 + 1)
--     A Kimberely não entra: sem departamento, o JOIN não encontra região. 70 + 36 = 106.
SELECT r.region_name, COUNT(*) AS funcionarios
  FROM employees e
  JOIN departments d ON d.department_id = e.department_id
  JOIN locations   l ON l.location_id   = d.location_id
  JOIN countries   c ON c.country_id    = l.country_id
  JOIN regions     r ON r.region_id     = c.region_id
 GROUP BY r.region_name
 ORDER BY funcionarios DESC;

-- 13. Histórico de mudanças de cargo   -- 10 linhas
--     A tabela JOBS entra duas vezes, com aliases diferentes: uma para o cargo antigo, outra para o atual.
SELECT e.last_name, ja.job_title AS cargo_antigo, h.start_date, h.end_date,
       jn.job_title AS cargo_atual
  FROM job_history h
  JOIN employees e  ON e.employee_id = h.employee_id
  JOIN jobs      ja ON ja.job_id     = h.job_id
  JOIN jobs      jn ON jn.job_id     = e.job_id
 ORDER BY e.last_name, h.start_date;
