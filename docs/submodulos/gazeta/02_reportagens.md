# Submódulo 20.2 — Reportagens

Módulo pai: 20 — Jornal / Gazeta Patrimonial
Referência: Documento mestre seção 23.

## Objetivo

Textos mais detalhados sobre economia e cidade.

## Regras oficiais

- Reportagens são publicações mais narrativas e destacadas.
- Devem cobrir prisão, conquista de títulos, rivalidades, falência de NPC, grandes obras, eventos especiais, disputas de leilões, parcerias empresariais, projetos sociais e escândalos.
- Reportagens devem ser menos frequentes que notícias comuns.
- Eventos de alta importância podem virar manchete/reportagem.
- O tom pode variar conforme reputação, gravidade, impacto público e envolvidos.

## Estado atual

- Não implementado como sistema ativo.
- Rivalidades e falas públicas dos NPCs já estão documentadas como requisito.
- Regras consolidadas em `docs/regras/regras_gazeta.md`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar entidade NewsItem e fila de notícias.
- Criar gatilhos por eventos de leilão, compra, título, prisão, falência e parceria.
- Criar critérios de importância para elevar notícia a reportagem.
- Criar painel/UI da Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
