# Submódulo 7.1 — Classes S, A, B, C e D

Módulo pai: 7 — Vocação Regional e Localização
Referência: Documento mestre seção 10 e módulo oficial 7.

## Objetivo

Escala geral de qualidade territorial.

## Estado atual

- Parcial funcional.
- Bairros possuem classe S/A/B/C/D e lotes herdam `location_class`.
- A classe entra no preço do terreno e no teto de valorização imobiliária.
- `LocationVocationFitProcessor` compara a classe do lote com `recommended_class` do empreendimento, gerando bônus ou penalidade moderada no score de compatibilidade.
- O score alimenta valorização, risco, UI do lote e escolha simples dos NPCs.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Expor motivo legível de classe na UI, além da faixa adequado/neutro/ruim.
- Integrar consultores e dados de mercado como melhorias de leitura da classe.
- Usar classe no planejamento avançado de desbloqueios e política urbana.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
