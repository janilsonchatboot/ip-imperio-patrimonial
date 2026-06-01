# Submódulo 15.3 — Notificações institucionais

Módulo pai: 15 — Sistema de Governança Patrimonial
Referência: Documento mestre seção 18.

## Objetivo

Avisos oficiais e prazos.

## Estado atual

- Parcial funcional.
- `GameState` emite eventos de governança para multa aplicada e mudança de estado legal.
- O painel genérico de Governança exibe o estado atual, restrições e contas pendentes.
- Ainda não existe fluxo completo de aviso oficial com prazo, resposta do jogador e histórico institucional.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar notificações oficiais com prazo e consequência.
- Integrar eventos de governança ao sistema visual de notificações conforme severidade.
- Criar histórico consultável de avisos, multas, acordos e respostas.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
