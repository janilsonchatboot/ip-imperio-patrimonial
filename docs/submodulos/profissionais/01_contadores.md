# Submódulo 17.1 — Contadores

Módulo pai: 17 — Profissionais, Habilidades e Educação
Referência: Documento mestre seção 20.

## Objetivo

Impostos, multas, obrigações e eficiência fiscal.

## Estado atual

- **MVP implementado.** Catálogo com 3 níveis de contador (N1, N2, N3) no CSV `professional_types.csv`.
- Contratação e demissão funcionais via `GameState.hire_professional()` / `fire_professional()`.
- Contador N1 disponível a partir do nível Aprendiz (1), N2 no Prata (3), N3 no Ouro (5) e Escritório de Contabilidade no nível 5.
- Custo mensal de R$ 300 (N1), R$ 3.000 (N2), R$ 9.000 (N3) e R$ 18.000 para escritório completo, integrado ao `monthly_costs` do participante.
- Profissional obrigatório para governança apenas quando algum ativo construído declara `requires_accountant=true` no catálogo; imóveis residenciais simples nível 1 não puxam multa.
- NPCs contratam contador automaticamente ao atingir nível Bronze.
- Eventos `PROFESSIONAL_HIRED` / `PROFESSIONAL_FIRED` emitidos no `EventBus`.
- `ProfessionalProcessor.has_accountant()` disponível para consulta.
- 28 testes GUT validam contratação/demissão/regras, incluindo a escada de liberação dos contadores.

## Integrações esperadas

- ✅ Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- ✅ Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- ✅ NPCs contratam automaticamente (Módulo 14).
- ✅ Governança multa ausência de contador quando há ativo que exige contador (Módulo 15).
- Pendente: Notificações e Gazeta.
- Pendente: UI de contratação/demissão via `UIManager`/`PanelRegistry`.

## Pendências

- UI de contratação/demissão no painel do jogador.
- Notificações toast para eventos de profissional.
- Custo mensal debitado automaticamente no ciclo econômico.
- Dicas fiscais geradas por contador.

## Critério de conclusão

Parcial. Catálogo, contratação, demissão, eventos, governança e NPCs implementados. Falta UI e notificações.
