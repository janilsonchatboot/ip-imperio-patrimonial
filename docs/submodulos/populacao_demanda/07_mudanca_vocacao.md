# Submódulo 6.7 — Mudança de vocação regional

Módulo pai: 6 — População, Demanda e Crescimento Urbano
Referência: Documento mestre seção 9.

## Objetivo

Alterações graduais de vocação por comportamento da cidade.

## Estado atual

- Implementado como leitura dinâmica mensal no `PopulationSystem`.
- A vocação base continua vindo de `data/balance/neighborhoods.csv` e fica preservada em `base_regional_vocation`.
- A leitura atual fica em `dynamic_regional_vocation`/`regional_vocation`.
- O sistema usa população, ocupação, demanda comercial, demanda de serviços, demanda turística, demanda logística, UPT comercial/turística, empregos, degradação e score de crescimento urbano.
- Quando a vocação muda em relação ao retrato anterior, `GameState.recalculate_regional_population_demand()` emite `regional_vocation_changed`.
- `PopulationNewsConnector` publica notícia na Gazeta quando a vocação dinâmica muda.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Calibrar limiares e transições graduais além do primeiro corte automático.
- Integrar mudança de vocação com estratégias avançadas de NPCs, precificação fina, turismo sazonal e desbloqueio de negócios maiores.
- Criar histórico visível de vocação por bairro na UI regional.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
