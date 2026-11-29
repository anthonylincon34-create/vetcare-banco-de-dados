-- 10 relatórios com SELECT, WHERE, ORDER BY e JOIN.

-- 1. Histórico clínico completo de cada paciente.
SELECT p.nome paciente, t.nome tutor, c.agendada_para, c.status, v.nome veterinario
FROM consultas c JOIN pacientes p ON p.id=c.paciente_id
JOIN tutores t ON t.id=p.tutor_id JOIN veterinarios v ON v.id=c.veterinario_id
WHERE c.status='realizada' ORDER BY c.agendada_para DESC;

-- 2. Próximas consultas agendadas com contato do tutor.
SELECT c.agendada_para, p.nome paciente, t.nome tutor, tel.telefone, v.nome veterinario
FROM consultas c JOIN pacientes p ON p.id=c.paciente_id
JOIN tutores t ON t.id=p.tutor_id JOIN tutor_telefones tel ON tel.tutor_id=t.id
JOIN veterinarios v ON v.id=c.veterinario_id
WHERE c.status='agendada' ORDER BY c.agendada_para;

-- 3. Consultas de uma especialidade veterinária.
SELECT v.especialidade, v.nome veterinario, p.nome paciente, c.agendada_para, c.status
FROM consultas c JOIN veterinarios v ON v.id=c.veterinario_id JOIN pacientes p ON p.id=c.paciente_id
WHERE v.especialidade='Cardiologia' ORDER BY c.agendada_para DESC;

-- 4. Procedimentos e valores por consulta.
SELECT c.id consulta_id, c.agendada_para, p.nome paciente, s.nome servico,
       cs.quantidade, cs.preco_unitario, cs.quantidade*cs.preco_unitario total
FROM consulta_servicos cs JOIN consultas c ON c.id=cs.consulta_id
JOIN pacientes p ON p.id=c.paciente_id JOIN servicos s ON s.id=cs.servico_id
WHERE c.status='realizada' ORDER BY c.agendada_para DESC, s.nome;

-- 5. Total faturado por tutor (atributo derivado), apenas tutores com movimento.
SELECT t.id, t.nome, SUM(cs.quantidade*cs.preco_unitario) total_gasto
FROM tutores t JOIN pacientes p ON p.tutor_id=t.id JOIN consultas c ON c.paciente_id=p.id
JOIN consulta_servicos cs ON cs.consulta_id=c.id
WHERE c.status='realizada' GROUP BY t.id,t.nome ORDER BY total_gasto DESC;

-- 6. Pacientes com microchip e dados do tutor.
SELECT p.nome paciente, p.especie, m.codigo, m.instalado_em, t.nome tutor
FROM microchips m JOIN pacientes p ON p.id=m.paciente_id JOIN tutores t ON t.id=p.tutor_id
WHERE m.instalado_em >= DATE '2025-01-01' ORDER BY m.instalado_em DESC;

-- 7. Pacientes com mais de uma consulta realizada (idade derivada na projeção).
SELECT p.nome, p.especie, DATE_PART('year', AGE(CURRENT_DATE,p.data_nascimento))::int idade_anos,
       COUNT(c.id) consultas_realizadas, t.nome tutor
FROM pacientes p JOIN tutores t ON t.id=p.tutor_id JOIN consultas c ON c.paciente_id=p.id
WHERE c.status='realizada' GROUP BY p.id,t.nome ORDER BY consultas_realizadas DESC,p.nome;

-- 8. Serviços mais usados em consultas realizadas.
SELECT s.nome, s.categoria, SUM(cs.quantidade) unidades, COUNT(DISTINCT c.id) consultas
FROM servicos s JOIN consulta_servicos cs ON cs.servico_id=s.id JOIN consultas c ON c.id=cs.consulta_id
WHERE c.status='realizada' GROUP BY s.id ORDER BY unidades DESC,s.nome;

-- 9. Consultas canceladas ou com falta por veterinário.
SELECT v.nome veterinario, v.especialidade, c.status, c.agendada_para, p.nome paciente
FROM consultas c JOIN veterinarios v ON v.id=c.veterinario_id JOIN pacientes p ON p.id=c.paciente_id
WHERE c.status IN ('cancelada','faltou') ORDER BY v.nome,c.agendada_para DESC;

-- 10. Agenda por cidade do tutor, dentro de um período.
SELECT t.cidade, c.agendada_para, p.nome paciente, t.nome tutor, v.nome veterinario
FROM consultas c JOIN pacientes p ON p.id=c.paciente_id JOIN tutores t ON t.id=p.tutor_id
JOIN veterinarios v ON v.id=c.veterinario_id
WHERE c.agendada_para >= TIMESTAMPTZ '2025-01-01 00:00:00-03'
  AND t.cidade='Campinas' AND c.status <> 'cancelada'
ORDER BY t.cidade,c.agendada_para;
