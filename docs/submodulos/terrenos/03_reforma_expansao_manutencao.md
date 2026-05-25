# Submódulo 4.3 — Reforma, expansão e manutenção

Módulo pai: 4 — Terrenos, Imóveis e Construções
Referência: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Objetivo

Melhorias, aumento de capacidade, custos recorrentes e conservação.

## Regras oficiais

- Reforma melhora valor, atratividade, estado visual e risco de degradação.
- Expansão aumenta capacidade, UPT ocupada, custo, receita potencial e complexidade.
- Manutenção evita degradação, abandono, queda de renda e perda de valor.
- Construções maiores exigem mais profissionais, utilidades e gestão.
- Falta de manutenção pode levar a ativo degradado, interditado, abandonado ou levado a leilão.

## Estado atual

- Parcial.
- O protótipo já permite compra de lote, construção e persistência básica do estado do mapa.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar operações de reforma e expansão.
- Criar manutenção recorrente no ciclo mensal.
- Criar regras de degradação por falta de manutenção.
- Integrar estados visuais premium/degradado/abandonado.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
