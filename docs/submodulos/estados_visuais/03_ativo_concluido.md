# Submódulo 5.3 — Ativo concluído

Módulo pai: 5 — Estados Visuais dos Ativos
Referência: Documento mestre seção 8.5 e módulo oficial 5.

## Objetivo

Visual base de imóvel ou negócio operacional.

## Estado atual

- Parcial.
- O mapa já diferencia lote disponível, selecionado e comprado.
- `visual_state = ativo_concluido` já é persistido quando construção instantânea ou obra concluída cria ativo operacional.
- Construções são representadas por geometria procedural simples.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Diferenciar visual concluído por categoria do ativo.
- Integrar estado concluído com manutenção, utilidades, profissionais, renda e fiscalização.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
