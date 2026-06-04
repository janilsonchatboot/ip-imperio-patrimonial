# Submódulo 6.6 — Crescimento urbano

Módulo pai: 6 — População, Demanda e Crescimento Urbano
Referência: Documento mestre seção 9.

## Objetivo

Expansão regional com infraestrutura e investimentos.

## Estado atual

- Parcialmente implementado.
- `urban_growth_score` é calculado por bairro no `GameState`.
- O score inicial considera população, prédios ativos, UPT comercial e UPT turística.
- Os pesos ficam em `data/balance/urban_growth_rules.csv`.
- Marcos cívicos por população já existem como primeiro efeito visual do crescimento urbano: ao chegar a 5.000 habitantes, o bairro recebe Monumento da Biblia Crista, Igreja Crista da Cruz Vazia e Delegacia de Policiamento Imperial.
- O domínio fica em `scripts/map/civic_landmark_processor.gd`; o `GameState` apenas chama o processador, persiste `civic_landmarks_built` e emite `civic_landmark_built`.
- O popup desses marcos é informativo e separado da gestão: história da construção, razão do surgimento, função na cidade, efeito no bairro e evento relacionado ficam no card do local.
- O score ainda não altera valorização, vocação, desbloqueio de negócios ou interesse dos NPCs.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Usar crescimento urbano para valorização regional e mudança de classe/vocação.
- Integrar empregos, fluxo, infraestrutura e utilidades.
- Criar eventos `urban_growth_changed`, `regional_decay_started` e `regional_recovery_started`.
- Fazer Gazeta e notificações reagirem a crescimento ou queda regional relevante.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
