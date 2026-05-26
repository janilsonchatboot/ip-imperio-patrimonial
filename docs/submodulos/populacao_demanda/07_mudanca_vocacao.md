# Submódulo 6.7 — Mudança de vocação regional

Módulo pai: 6 — População, Demanda e Crescimento Urbano
Referência: Documento mestre seção 9.

## Objetivo

Alterações graduais de vocação por comportamento da cidade.

## Estado atual

- Não implementado como mudança automática.
- O sistema já calcula insumos iniciais para mudança futura: população, ocupação, demanda comercial, demanda de serviços, UPT comercial/turística e score de crescimento urbano.
- A vocação base continua vindo de `data/balance/neighborhoods.csv`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Definir limiares de mudança de vocação em `data/balance/urban_growth_rules.csv`.
- Criar transições graduais: residencial, mista, comercial, turística, logística, premium e degradada.
- Emitir `regional_vocation_changed`.
- Integrar mudança de vocação com Gazeta, NPCs, precificação, turismo e desbloqueio de negócios maiores.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
