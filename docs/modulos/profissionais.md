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
- 4 profissionais MVP imediatamente funcionais:
  - **Contador N1** (R$ 3.000/mês) — nível Aprendiz, cobre ativos que exigem contador.
  - **Gerente N1** (R$ 5.000/mês) — nível Bronze, cobre ativos que exigem gerente.
  - **Consultor de Leilões** (R$ 4.000/mês, bônus operacional +1) — nível Bronze.
  - **Gestor Patrimonial** (R$ 6.000/mês, bônus operacional +2) — nível Prata.
- **12 profissionais adicionais** no catálogo (contadores N2/N3, gerente N2, advogados, auditores, diretor executivo, etc.) — prontos para UI.
- **Bônus operacional** (limite de leilões) e **bônus de investimento** (limite de ações) integrados a `Participant.get_operational_limits()`.
- **Governança** multa participantes sem contador ou gerente obrigatório apenas quando algum ativo construído declara essa exigência.
- **NPCs** contratam profissionais automaticamente:
  - Contador ao atingir nível Bronze.
  - Gerente ao atingir nível Prata.
  - Consultor de Leilões se personalidade for agressiva/empresarial/especuladora.
  - Gestor Patrimonial se tiver 3+ ativos.
- 24 testes GUT (65 asserts) validam todo o fluxo.
- Pendente: UI de contratação/demissão, notificações toast e custo automático no ciclo mensal.

## Pendências principais

- UI de contratação/demissão no painel do jogador.
- Notificações toast para eventos de profissional.
- Custo mensal dos profissionais debitado automaticamente no ciclo econômico.
- Integração completa com Governança (multas por falta de profissional obrigatório por ativo — já implementada).
- Dicas e alertas gerados por profissionais.
- Cursos e habilidades para evolução do jogador.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
