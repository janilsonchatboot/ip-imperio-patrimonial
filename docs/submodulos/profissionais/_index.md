# Submódulos — Módulo 17 — Profissionais, Habilidades e Educação

Este índice organiza a documentação do Módulo 17 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar contadores, advogados, auditores, gerentes, diretoria, consultores, cursos, habilidades, dicas e oportunidades.

## Submódulos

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

- **MVP implementado.** Catálogo de 16 profissionais carregado de `professional_types.csv`.
- `ProfessionalProcessor` (RefCounted estático) implementado.
- Contratação/demissão via `GameState` com eventos `PROFESSIONAL_HIRED`/`PROFESSIONAL_FIRED`.
- 4 profissionais MVP funcionais (contador N1, gerente N1, consultor leilões, gestor patrimonial) + 12 adicionais no catálogo.
- Bônus operacional (+leilões) e de investimento (+ações) integrados aos limites operacionais.
- Governança multa ausência de contador/gerente obrigatório apenas quando algum ativo construído declara essa exigência no catálogo; imóveis residenciais simples nível 1 não geram multa de profissional.
- NPCs contratam automaticamente conforme nível e personalidade.
- 24 testes GUT validam todo o fluxo.

Detalhamento por submódulo:

| # | Submódulo | Status |
|---:|---|---|
| 1 | Contadores | **MVP** — contratação, custo, governança, NPCs |
| 2 | Advogados | Catálogo no CSV, sem ativação |
| 3 | Auditores | Catálogo no CSV, sem ativação |
| 4 | Gerentes e gestores | **MVP** — gerente N1/N2, gestor patrimonial, gestor investimentos |
| 5 | Diretoria executiva | Catálogo no CSV, sem ativação |
| 6 | Consultores | **MVP** — consultor de leilões com bônus operacional |
| 7 | Cursos e habilidades | Não implementado |
| 8 | Dicas e oportunidades | Não implementado |

## Pendências macro

- UI de contratação/demissão no painel do jogador.
- Notificações toast para eventos de profissional.
- Custo mensal debitado automaticamente no ciclo econômico.
- Ativação de advogados, auditores e diretoria executiva.
- Cursos e habilidades para evolução do jogador.
- Dicas e alertas gerados por profissionais contratados.
