# Submódulo 4.6 — Estados operacionais do ativo

Módulo pai: 4 — Terrenos, Imóveis e Construções
Referência: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Objetivo

Ativo disponível, ocupado, degradado, interditado, em leilão ou recuperação.

## Regras oficiais

Estados essenciais:

| Estado | Função |
|---|---|
| Terreno vazio | sem construção; pode iniciar construção ou leilão |
| Obra em andamento | consome recursos e não gera receita plena |
| Construção concluída/ativa | ativo operacional e gerador de renda |
| Reformada/ampliada/premium | maior valor, renda, atratividade e reputação |
| Abandonado/fechado/degradado | reduz valor, renda e atratividade regional |
| Em leilão/interditado/recuperação | ativo sob disputa, bloqueio ou execução |

Esses estados operacionais são representados visualmente pelo Módulo 5.

## Estado atual

- Parcial.
- O protótipo já permite compra de lote, construção, obra em andamento e persistência básica do estado do mapa.
- O estado `under_construction` já é usado para obra em andamento.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar premium, degradado, abandonado, interditado e recuperação.
- Integrar estados com renda, manutenção, leilão, governança, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
