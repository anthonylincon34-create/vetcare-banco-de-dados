-- Demonstração CRUD isolada: todos os dados criados neste bloco são revertidos.
BEGIN;

-- CREATE: inserir tutor e paciente.
INSERT INTO tutores (id,nome,cpf,data_nascimento,logradouro,numero,bairro,cidade,uf,cep)
VALUES (900001,'Demonstração CRUD','99999999999',DATE '1990-05-20','Rua Exemplo','10','Centro','Campinas','SP','13000000');
INSERT INTO pacientes (id,tutor_id,nome,especie,raca,sexo,data_nascimento,peso_kg)
VALUES (900001,900001,'Bidu Demo','cão','SRD','M',DATE '2022-03-01',12.50);

-- READ: consultar os registros recém-criados.
SELECT t.nome AS tutor, p.nome AS paciente, p.especie, p.peso_kg
FROM tutores t JOIN pacientes p ON p.tutor_id=t.id
WHERE t.id=900001
ORDER BY p.nome;

-- UPDATE: atualizar o peso do paciente.
UPDATE pacientes SET peso_kg=13.20 WHERE id=900001;
SELECT id,nome,peso_kg FROM pacientes WHERE id=900001 ORDER BY nome;

-- DELETE: excluir o paciente e o tutor de demonstração.
DELETE FROM pacientes WHERE id=900001;
DELETE FROM tutores WHERE id=900001;
SELECT id,nome FROM tutores WHERE id=900001 ORDER BY id;

ROLLBACK;
