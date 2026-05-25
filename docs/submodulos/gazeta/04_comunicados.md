# Submódulo 20.4 — Comunicados

Módulo pai: 20 — Jornal / Gazeta Patrimonial
Referência: Documento mestre seção 23.

## Objetivo

Avisos oficiais do Império e órgãos.

## Regras oficiais

- Comunicados são avisos oficiais, institucionais ou operacionais.
- Devem cobrir avisos do Império, órgãos de governança, concessões, editais, fiscalização, bloqueios, abertura de áreas e chamadas públicas.
- Comunicados podem alimentar notificações quando forem importantes para ação do jogador.
- O tom deve ser mais formal que notícias e reportagens.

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
- Criar gatilhos institucionais por governança, concessões e desbloqueio de áreas.
- Criar painel/UI da Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
