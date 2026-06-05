# Submódulo 5.6 — Ativo em leilão

Módulo pai: 5 — Estados Visuais dos Ativos
Referência: Documento mestre seção 8.5 e módulo oficial 5.

## Objetivo

Sinalização de ativo em disputa pública, privada ou forçada.

## Estado atual

- Parcial.
- `visual_state = em_leilao_publico` já é persistido quando um leilão público imperial é aberto.
- O mapa já aplica cor procedural para ativos em leilão.
- Estados reservados: `em_leilao_privado`, `em_leilao_forcado` e `em_leilao_concessao`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Diferenciar visualmente leilão público, privado, forçado e concessão.
- Integrar prazo, maior lance, participantes, notificações e Gazeta.
- Diferenciar visualmente venda privada expirada sem aceite, sem criar estado intermediário de espera do vendedor.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
