# Submódulo 20.6 — Eventos econômicos e sociais

Módulo pai: 20 — Jornal / Gazeta Patrimonial
Referência: Documento mestre seção 23.

## Objetivo

Cobertura de mercado, filantropia e crises.

## Regras oficiais

- Este submódulo cobre eventos econômicos, sociais, turísticos, urbanos e institucionais.
- Deve noticiar turismo, infraestrutura, transporte, sazonalidade, concessões, papéis, projetos sociais, crises, falências e mudanças regionais.
- Eventos de turismo podem destacar cruzeiros, alta temporada, novos voos, pontes, porto, aeroporto e efeitos em hotéis/restaurantes.
- Eventos sociais podem destacar doações, títulos, instituições e projetos comunitários.
- Eventos econômicos relevantes podem afetar reputação, papéis, NPCs e oportunidades futuras.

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
- Criar gatilhos por turismo, infraestrutura, investimentos e filantropia.
- Criar painel/UI da Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
