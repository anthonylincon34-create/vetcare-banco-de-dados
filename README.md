# VetCare — banco de dados de uma rede veterinária

Projeto acadêmico de Modelagem de Banco de Dados. O cenário e os dados são fictícios. Leia e adapte as decisões do modelo para conseguir explicar cada uma delas na apresentação.

## 1. Cenário

A VetCare é uma rede fictícia de hospitais veterinários com atendimento em várias cidades. A equipe precisa substituir planilhas separadas por um banco único para registrar tutores, animais, veterinários, consultas, procedimentos, telefones e identificação por microchip. O sistema deve evitar consultas sem paciente ou profissional válido, registrar os procedimentos realizados e manter o preço praticado na data do atendimento.

O projeto atende ao requisito acadêmico de pelo menos cinco entidades e demonstra os três tipos de cardinalidade. O conjunto de dados didático contém 500 tutores, pacientes, veterinários, microchips e serviços; 1.000 consultas; 1.000 telefones; e 2.000 linhas de procedimentos associados a consultas. Os dados são sintéticos e não identificam pessoas reais.

**Atributos do MER:**

- Simples: espécie do paciente, estado da consulta e preço do serviço.
- Composto: endereço do tutor (logradouro, número, complemento, bairro, cidade, UF e CEP), armazenado em colunas atômicas no modelo relacional.
- Multivalorado: telefones do tutor, separados na entidade `tutor_telefones`.
- Derivados: idade do paciente, calculada a partir da data de nascimento; total gasto por tutor, calculado pelas consultas e serviços. Não são armazenados como valores redundantes.
- Chaves primárias: identificadores artificiais `id` nas entidades; na associação, PK composta por consulta e serviço.

**Regras de negócio:** um tutor pode cadastrar vários pacientes; cada paciente pertence a um tutor. Cada paciente pode ter zero ou um microchip, e cada microchip pertence a exatamente um paciente. Uma consulta pertence a um paciente e a um veterinário; cada um pode participar de várias consultas. Uma consulta pode incluir vários serviços e um serviço pode aparecer em várias consultas, resolvido pela tabela associativa `consulta_servicos`, que guarda quantidade e preço unitário no momento do atendimento.

## 2. Modelagem Conceitual

O DER abaixo mostra as entidades, atributos relevantes, chaves e cardinalidades. `0..1` indica participação opcional no lado do microchip; `1` indica participação obrigatória.

![Diagrama Entidade-Relacionamento](diagrams/der.svg)

Arquivo editável do diagrama: [`diagrams/der.mmd`](diagrams/der.mmd).

## 3. Modelagem Lógica

| Relação | Atributos e tipos | Chaves |
|---|---|---|
| `tutores` | `id BIGINT`, `nome VARCHAR(120)`, `cpf CHAR(11)`, `data_nascimento DATE`, `logradouro VARCHAR(120)`, `numero VARCHAR(20)`, `complemento VARCHAR(60)`, `bairro VARCHAR(80)`, `cidade VARCHAR(80)`, `uf CHAR(2)`, `cep CHAR(8)`, `criado_em TIMESTAMPTZ` | PK `id`; UNIQUE `cpf` |
| `tutor_telefones` | `tutor_id BIGINT`, `telefone VARCHAR(20)`, `tipo VARCHAR(15)` | PK (`tutor_id`, `telefone`); FK `tutor_id` |
| `veterinarios` | `id BIGINT`, `nome VARCHAR(120)`, `crmv VARCHAR(20)`, `especialidade VARCHAR(80)`, `email VARCHAR(160)` | PK `id`; UNIQUE `crmv`, `email` |
| `pacientes` | `id BIGINT`, `tutor_id BIGINT`, `nome VARCHAR(80)`, `especie VARCHAR(20)`, `raca VARCHAR(60)`, `sexo CHAR(1)`, `data_nascimento DATE`, `peso_kg NUMERIC(6,2)` | PK `id`; FK `tutor_id` |
| `microchips` | `id BIGINT`, `paciente_id BIGINT`, `codigo VARCHAR(30)`, `instalado_em DATE` | PK `id`; UNIQUE `paciente_id`, `codigo`; FK `paciente_id` |
| `servicos` | `id BIGINT`, `codigo VARCHAR(20)`, `nome VARCHAR(120)`, `categoria VARCHAR(40)`, `preco_base NUMERIC(10,2)`, `ativo BOOLEAN` | PK `id`; UNIQUE `codigo` |
| `consultas` | `id BIGINT`, `paciente_id BIGINT`, `veterinario_id BIGINT`, `agendada_para TIMESTAMPTZ`, `status VARCHAR(20)`, `observacoes TEXT` | PK `id`; FKs `paciente_id`, `veterinario_id` |
| `consulta_servicos` | `consulta_id BIGINT`, `servico_id BIGINT`, `quantidade SMALLINT`, `preco_unitario NUMERIC(10,2)` | PK (`consulta_id`, `servico_id`); FKs `consulta_id`, `servico_id` |

Relacionamentos: `tutores 1:N pacientes`; `tutores 1:N tutor_telefones`; `pacientes 1:0..1 microchips`; `pacientes 1:N consultas`; `veterinarios 1:N consultas`; `consultas N:N servicos`, implementado por `consulta_servicos`.

## 4. Modelagem Física

O banco foi pensado para PostgreSQL, compatível com o Supabase. Execute os arquivos na ordem indicada no SQL Editor do projeto Supabase:

1. [`sql/01_schema.sql`](sql/01_schema.sql) — tabelas, tipos, chaves, validações e índices.
2. [`sql/02_seed.sql`](sql/02_seed.sql) — população sintética reproduzível.
3. [`sql/03_crud.sql`](sql/03_crud.sql) — exemplos transacionais de INSERT, SELECT, UPDATE e DELETE.
4. [`sql/04_relatorios.sql`](sql/04_relatorios.sql) — dez consultas para análise.

**Evidências:** as capturas reais da implementação, da estrutura das tabelas, da contagem de registros, do DER e das operações CRUD estão organizadas em [`evidencias/`](evidencias/).

## 5. Dados

`sql/02_seed.sql` usa `generate_series` e valores determinísticos, sem dados pessoais reais. As inserções respeitam as FKs e geram ao menos 500 linhas em cada tabela. Após a carga, confira as contagens com:

```sql
SELECT 'tutores' tabela, count(*) FROM tutores
UNION ALL SELECT 'tutor_telefones', count(*) FROM tutor_telefones
UNION ALL SELECT 'veterinarios', count(*) FROM veterinarios
UNION ALL SELECT 'pacientes', count(*) FROM pacientes
UNION ALL SELECT 'microchips', count(*) FROM microchips
UNION ALL SELECT 'servicos', count(*) FROM servicos
UNION ALL SELECT 'consultas', count(*) FROM consultas
UNION ALL SELECT 'consulta_servicos', count(*) FROM consulta_servicos;
```

## 6. CRUD

`sql/03_crud.sql` contém um fluxo demonstrativo dentro de transação: cria tutor e paciente, consulta os registros, atualiza o peso e exclui os registros de demonstração. O script termina com `ROLLBACK`, portanto a execução não deixa esses registros temporários na base. Para comprovar no Supabase, execute cada operação (ou o bloco completo) e salve capturas reais dos resultados em `evidencias/crud/`.

## 7. Relatórios

As dez consultas de [`sql/04_relatorios.sql`](sql/04_relatorios.sql) usam `SELECT`, filtros `WHERE`, ordenação `ORDER BY` e junções entre tabelas para responder perguntas sobre histórico clínico, agenda, serviços, tutores, microchips, faturamento e produtividade.

## Checklist antes da entrega

- [ ] Executar o script de relatórios no Supabase e conferir as dez consultas.
- [x] Adicionar capturas reais da estrutura, dos dados, do DER e das operações CRUD em `evidencias/`.
- [ ] Revisar o material e adaptar a redação/decisões para refletir o entendimento do estudante.
- [x] Publicar esta pasta como repositório público no GitHub e confirmar que o link abre sem login.
