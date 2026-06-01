# Submódulo 19.1 — Reputação institucional

Módulo pai: 19 — Reputação e Relacionamentos Institucionais
Referência: Documento mestre seção 22.

## Objetivo

Relação com Império, concessões e órgãos.

## Estado atual

- Parcial funcional.
- `Participant.adjust_reputation("institutional", valor)` altera a reputação institucional e aplica efeitos práticos.
- Reputação institucional abaixo de -40 bloqueia concessões; recuperação institucional pode remover esse bloqueio quando o estado legal permite.
- Governança mensal reduz reputação institucional por contas atrasadas e concede bônus por mês limpo.
- Requisitos de concessão e alguns desbloqueios territoriais já consultam reputação institucional.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar histórico detalhado de causas e recuperação.
- Integrar títulos, filantropia, órgãos físicos e relação com o Império.
- Criar UI dedicada de reputação institucional.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
