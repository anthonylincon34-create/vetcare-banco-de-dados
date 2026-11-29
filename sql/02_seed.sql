-- Carga sintética, determinística e reproduzível. Execute após 01_schema.sql.
-- Popula cada tabela com pelo menos 500 registros.

INSERT INTO tutores (id,nome,cpf,data_nascimento,logradouro,numero,complemento,bairro,cidade,uf,cep)
SELECT n, 'Tutor ' || lpad(n::text,4,'0'), lpad((10000000000+n)::text,11,'0'),
       DATE '1960-01-01' + (n % 15000), 'Rua das Palmeiras', (n % 999 + 1)::text,
       CASE WHEN n % 3 = 0 THEN 'Apto ' || n ELSE NULL END, 'Centro',
       (ARRAY['São Paulo','Campinas','Santos','Ribeirão Preto','Sorocaba'])[(n-1)%5+1],
       (ARRAY['SP','SP','SP','SP','SP'])[(n-1)%5+1], lpad((10000000+n)::text,8,'0')
FROM generate_series(1,500) AS g(n);

INSERT INTO tutor_telefones (tutor_id,telefone,tipo)
SELECT ((n-1)%500)+1, '+55119' || lpad((10000000+n)::text,8,'0'),
       CASE WHEN n <= 500 THEN 'celular' ELSE 'residencial' END
FROM generate_series(1,1000) AS g(n);

INSERT INTO veterinarios (id,nome,crmv,especialidade,email)
SELECT n, 'Dra. Veterinária ' || lpad(n::text,4,'0'), 'CRMV-SP-' || lpad(n::text,6,'0'),
       (ARRAY['Clínica geral','Dermatologia','Cardiologia','Ortopedia','Oftalmologia'])[(n-1)%5+1],
       'vet' || n || '@vetcare.example'
FROM generate_series(1,500) AS g(n);

INSERT INTO pacientes (id,tutor_id,nome,especie,raca,sexo,data_nascimento,peso_kg)
SELECT n, n, 'Paciente ' || lpad(n::text,4,'0'),
       (ARRAY['cão','gato','ave','coelho','réptil'])[(n-1)%5+1],
       (ARRAY['SRD','Persa','Calopsita','Mini Lop','Jiboia'])[(n-1)%5+1],
       (ARRAY['M','F','I'])[(n-1)%3+1], DATE '2018-01-01' + (n % 2500),
       (2 + (n % 400)::numeric / 10)::numeric(6,2)
FROM generate_series(1,500) AS g(n);

INSERT INTO microchips (id,paciente_id,codigo,instalado_em)
SELECT n, n, 'VET' || lpad(n::text,12,'0'), DATE '2024-01-01' + (n % 900)
FROM generate_series(1,500) AS g(n);

INSERT INTO servicos (id,codigo,nome,categoria,preco_base,ativo)
SELECT n, 'SRV' || lpad(n::text,5,'0'),
       (ARRAY['Consulta','Exame','Vacina','Procedimento','Retorno'])[(n-1)%5+1] || ' especializado ' || n,
       (ARRAY['Consulta','Diagnóstico','Preventivo','Cirúrgico','Acompanhamento'])[(n-1)%5+1],
       (50 + (n % 450))::numeric(10,2), TRUE
FROM generate_series(1,500) AS g(n);

INSERT INTO consultas (id,paciente_id,veterinario_id,agendada_para,status,observacoes)
SELECT n, ((n-1)%500)+1, ((n*7-1)%500)+1,
       TIMESTAMPTZ '2025-01-01 08:00:00-03' + (n * INTERVAL '18 hours'),
       CASE
         WHEN TIMESTAMPTZ '2025-01-01 08:00:00-03' + (n * INTERVAL '18 hours') < now()
           THEN (ARRAY['realizada','realizada','cancelada','faltou'])[(n-1)%4+1]
         WHEN n % 3 = 0 THEN 'cancelada'
         ELSE 'agendada'
       END,
       'Registro de atendimento sintético ' || n
FROM generate_series(1,1000) AS g(n);

INSERT INTO consulta_servicos (consulta_id,servico_id,quantidade,preco_unitario)
SELECT c.id, s.id, 1, s.preco_base
FROM consultas c
CROSS JOIN LATERAL unnest(ARRAY[((c.id*2-2)%500)+1, ((c.id*2-1)%500)+1]) AS x(service_id)
JOIN servicos s ON s.id = x.service_id;

-- Após a carga, os ids explícitos já avançam a identidade; redefine os próximos valores.
SELECT setval(pg_get_serial_sequence('tutores','id'), (SELECT max(id) FROM tutores));
SELECT setval(pg_get_serial_sequence('veterinarios','id'), (SELECT max(id) FROM veterinarios));
SELECT setval(pg_get_serial_sequence('pacientes','id'), (SELECT max(id) FROM pacientes));
SELECT setval(pg_get_serial_sequence('microchips','id'), (SELECT max(id) FROM microchips));
SELECT setval(pg_get_serial_sequence('servicos','id'), (SELECT max(id) FROM servicos));
SELECT setval(pg_get_serial_sequence('consultas','id'), (SELECT max(id) FROM consultas));
