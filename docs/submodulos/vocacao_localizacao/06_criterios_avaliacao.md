# Submódulo 7.6 — Critérios de avaliação regional

Módulo pai: 7 — Vocação Regional e Localização
Referência: Documento mestre seção 10 e módulo oficial 7.

## Objetivo

Fatores usados para medir localização e vocação.

## Estado atual

- Parcial funcional.
- A avaliação central está em `LocationVocationFitProcessor.calculate_fit(subject, building_data, regional_population)`.
- Entradas principais: classe do lote, vocação base, `dynamic_regional_vocation`, demanda regional/setorial, turismo, logística e dados do empreendimento (`category`, `ideal_vocation`, `recommended_class`).
- Saída pública: `score`, `band`, `label`, `reason`, `reason_label`, `base_vocation`, `dynamic_vocation`, `revenue_factor`, `valuation_factor`, `risk_factor` e `npc_score_bonus`.
- Faixas atuais: `adequado`, `neutro` e `ruim`.
- Fatores são moderados para evitar explosão econômica: receita operacional fica limitada, valorização tem impacto menor e risco é suavizado.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Expandir `reason_label` para uma análise detalhada por componente quando houver tela dedicada.
- Ajustar pesos com telemetria de balanceamento após mais empreendimentos.
- Incluir profissionais/consultores e dados de mercado como modificadores explícitos.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
