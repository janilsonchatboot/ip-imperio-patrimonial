# Submódulo 6.2 — Capacidade residencial

Módulo pai: 6 — População, Demanda e Crescimento Urbano
Referência: Documento mestre seção 9.

## Objetivo

Capacidade de moradia derivada de imóveis e UPT.

## Estado atual

- Parcialmente implementado.
- A capacidade residencial inicial é calculada a partir de `base_area_m2`, `upt_cost` e média simplificada de 4 pessoas por unidade.
- A ocupação usa demanda de mercado, classe de localização e estado visual do ativo.
- Ativos degradados, interditados ou bloqueados não entram na população ativa.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar tabela final de unidades/moradores por tipo e nível.
- Separar casa, apartamento, condomínio e prédio residencial.
- Fazer manutenção, infraestrutura e serviços essenciais afetarem ocupação.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
