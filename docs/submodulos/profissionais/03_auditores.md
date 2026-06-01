# Submódulo 17.3 — Auditores

Módulo pai: 17 — Profissionais, Habilidades e Educação
Referência: Documento mestre seção 20.

## Objetivo

Risco, conformidade e governança.

## Estado atual

- **Catálogo presente no CSV** (`professional_types.csv`) com 2 níveis de auditor (N1, N2).
- Ainda sem ativação: não é possível contratar auditores via `GameState`.
- Participantes possuem campo `professionals` funcional, mas auditores não estão no fluxo de contratação.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar catálogo de profissionais.
- Criar contratação, salário, nível, bônus e demissão.
- Integrar limites, eficiência, governança, leilões e dicas.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
