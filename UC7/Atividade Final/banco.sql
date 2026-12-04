CREATE DATABASE IF NOT EXISTS escola_electron_simples
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE escola_electron_simples;

CREATE TABLE IF NOT EXISTS usuarios(
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(100) NOT NULL UNIQUE,
    senha CHAR(32) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS alunos(
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    telefone VARCHAR(20) NOT NULL DEFAULT ''
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS cursos(
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    carga_horaria INT UNSIGNED NOT NULL,
    descricao VARCHAR(200) NOT NULL DEFAULT ''
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS matriculas(
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    aluno_id INT UNSIGNED NOT NULL,
    curso_id INT UNSIGNED NOT NULL,
    data_matricula DATE NOT NULL,
    CONSTRAINT uq_matricula_aluno_curso UNIQUE (aluno_id, curso_id),
    CONSTRAINT fk_matriculas_alunos FOREIGN KEY (aluno_id)
        REFERENCES alunos (id) ON DELETE RESTRICT,
    CONSTRAINT fk_matriculas_curso FOREIGN KEY (curso_id)
        REFERENCES cursos (id) ON DELETE RESTRICT
) ENGINE = InnoDB;

INSERT INTO usuarios ( usuario, senha ) VALUES(
    'admin', MD5('Aula#123')
)
ON DUPLICATE KEY UPDATE id = id;

CREATE USER IF NOT EXISTS 'escola_app'@'localhost'
    IDENTIFIED BY 'EscolaDB#2026!';

GRANT SELECT ON escola_electron_simples.usuarios TO 'escola_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON escola_electron_simples.alunos TO 'escola_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON escola_electron_simples.cursos TO 'escola_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON escola_electron_simples.matriculas TO 'escola_app'@'localhost';

USE escola_electron_simples;
SHOW TABLES;
SHOW CREATE TABLE matriculas;
SELECT usuario, CHAR_LENGTH(senha) AS tamanho_hase FROM usuarios;

-- pesquisa por nome de aluno:
SELECT id FROM alunos WHERE nome LIKE '%%'

SELECT alunos.nome,
       cursos.nome,
       matriculas.data_matricula
  FROM matriculas 
INNER JOIN alunos ON alunos.id = matriculas.aluno_id
INNER JOIN cursos ON cursos.id = matriculas.curso_id
ORDER BY matriculas.data_matricula;

SELECT alunos.nome,
       cursos.nome,
       matriculas.data_matricula
  FROM matriculas 
INNER JOIN alunos ON alunos.id = matriculas.aluno_id
INNER JOIN cursos ON cursos.id = matriculas.curso_id
WHERE alunos.nome LIKE '%Gabriel%'
ORDER BY matriculas.data_matricula;

WITH todas_relacoes AS (
    SELECT id AS matricula_id, aluno_id, curso_id FROM matriculas
    UNION
    SELECT NULL, id, NULL FROM alunos
    UNION
    SELECT NULL, NULL, id FROM cursos
)
SELECT
    t1.nome AS aluno,
    t2.nome AS curso,
    t3.data_matricula
FROM todas_relacoes tr
LEFT JOIN alunos t1 ON tr.aluno_id = t1.id
LEFT JOIN cursos t2 ON tr.curso_id = t2.id
LEFT JOIN matriculas t3 ON tr.matricula_id = t3.id
WHERE (
    t3.id IS NOT NULL 
    OR (tr.aluno_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM matriculas m WHERE m.aluno_id = tr.aluno_id))
    OR (tr.curso_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM matriculas m WHERE m.curso_id = tr.curso_id))
)
AND t1.nome LIKE '%a%';

-- pesquisa por nome de curso
SELECT nome, descricao FROM cursos WHERE nome LIKE '%z%';

-- Pesquisa por aluno menor
SELECT
alunos.nome AS aluno,
cursos.nome AS curso,
matriculas.data_matricula
FROM matriculas
RIGHT JOIN alunos ON matriculas.aluno_id = alunos.id
LEFT JOIN cursos ON matriculas.curso_id = cursos.id
WHERE alunos.nome LIKE '%g%' ORDER BY matriculas.data_matricula

-- Quantidade de alunos por curso
SELECT
COALESCE(cursos.nome, 'SEM CURSO'), cursos.descricao, COUNT(*) AS total_alunos
FROM matriculas
LEFT JOIN alunos ON matriculas.aluno_id = alunos.id
RIGHT JOIN cursos ON matriculas.curso_id = cursos.id
GROUP BY cursos.nome;

-- pesquisa de cursos mesmo sem alunos
SELECT
COALESCE(cursos.nome, 'SEM CURSO'), cursos.descricao, COUNT(matriculas.aluno_id) AS total_alunos
FROM matriculas
RIGHT JOIN cursos ON matriculas.curso_id = cursos.id
LEFT JOIN alunos ON matriculas.aluno_id = alunos.id
GROUP BY cursos.nome;