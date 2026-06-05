# Módulo 17 — Profissionais, Habilidades e Educação

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 20.

## Responsabilidade

Controlar contadores, advogados, auditores, gerentes, diretoria, consultores, cursos, habilidades, dicas e oportunidades.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Contadores | `01_contadores.md` |
| 2 | Advogados | `02_advogados.md` |
| 3 | Auditores | `03_auditores.md` |
| 4 | Gerentes e gestores | `04_gerentes_gestores.md` |
| 5 | Diretoria executiva | `05_diretoria_executiva.md` |
| 6 | Consultores | `06_consultores.md` |
| 7 | Cursos e habilidades | `07_cursos_habilidades.md` |
| 8 | Dicas e oportunidades | `08_dicas_oportunidades.md` |

## Implementação atual

- **MVP implementado.** Catálogo de 16 profissionais carregado de `data/balance/professional_types.csv`.
- `ProfessionalProcessor` (RefCounted estático): carregamento, validação, cálculo de bônus, consulta por nível e aplicação de contratação/demissão no participante.
- `ProfessionalFlowProcessor` monta o fluxo de contratação/demissão, incluindo transação de contratação e payload de evento.
- Contratação/demissão continuam expostas via `GameState.hire_professional()` / `fire_professional()`, mas o `GameState` apenas chama o fluxo, aplica o participante atualizado e emite `PROFESSIONAL_HIRED`/`PROFESSIONAL_FIRED`.
- A aba **Equipe** da Central de Gestão lista contratados, disponíveis, custo mensal, bônus e requisitos operacionais, com botões de **Detalhes**, **Contratar** e **Demitir** ligados às fachadas do `GameState`.
- `ProfessionalDetailDialog` abre uma ficha dedicada para cada profissional, com nome civil, retrato, função, capacidade, cobertura operacional, custo, nível e o que ele pode fazer.
- O fechamento mensal refresca os custos derivados do participante antes de gerar contas, fazendo o custo dos profissionais entrar no boleto operacional recorrente.
- Ativos construídos persistem `required_professional` e `requires_manager` quando o catálogo exigir profissional específico, permitindo alerta operacional na Central.
- 4 profissionais MVP imediatamente funcionais:
  - **Contador N1** (R$ 300/mês) — nível Aprendiz, cobre ativos que exigem contador.
  - **Gerente N1** (R$ 3.500/mês) — nível Bronze, cobre ativos que exigem gerente.
  - **Consultor de Leilões** (R$ 3.000/mês, bônus operacional +1) — nível Bronze.
  - **Gestor Patrimonial** (R$ 7.000/mês, bônus operacional +2) — nível Prata.
- **12 profissionais adicionais** no catálogo com custos revisados por pesquisa de mercado: contadores N2/N3, escritório contábil, gerentes N2/N3, advogados, auditor, diretor executivo, gestor de investimentos e especialistas de crédito/tributário.
- **Bônus operacional** (limite de leilões) e **bônus de investimento** (limite de ações) integrados a `Participant.get_operational_limits()`.
- **Governança** multa participantes sem contador ou gerente obrigatório apenas quando algum ativo construído declara essa exigência.
- **NPCs** contratam profissionais automaticamente:
  - Contador ao atingir nível Bronze.
  - Gerente ao atingir nível Prata.
  - Consultor de Leilões se personalidade for agressiva/empresarial/especuladora.
  - Gestor Patrimonial se tiver 3+ ativos.
- 26 testes GUT de profissionais e cobertura na suíte de painéis validam fluxo, custo mensal, escada de custos por mercado, popup de detalhes e ações da aba Equipe.
- Pendente: evolução por cursos/habilidades, dicas/oportunidades geradas por profissionais e UI dedicada mais profunda para auditores, advogados e diretoria.

## Pendências principais

- Dicas e alertas gerados por profissionais.
- Cursos e habilidades para evolução do jogador.
- UI avançada para áreas especializadas além do MVP operacional.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
