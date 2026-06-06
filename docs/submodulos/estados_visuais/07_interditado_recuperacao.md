# Submódulo 5.7 — Ativo interditado ou em recuperação

Módulo pai: 5 — Estados Visuais dos Ativos
Referência: Documento mestre seção 8.5 e módulo oficial 5.

## Objetivo

Estados ligados a governança, penalidade e recuperação legal/operacional.

## Estado atual

- Parcial.
- Os estados `interditado` e `em_recuperacao` já estão reservados em `visual_state` e possuem cores procedurais iniciais no `Lot.gd`.
- Ativos em `em_recuperacao` podem voltar a `ativo_concluido` no fechamento mensal quando a degradação regional cai e a ocupação volta a patamar saudável.
- Ainda não há regra de governança ou interdição operacional.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar interdição por fiscalização, licença, risco estrutural, irregularidade, profissional obrigatório ausente ou cassação temporária.
- Criar entrada ativa em recuperação por regularização, reforma, profissional, acordo de governança, troca de controlador ou investimento.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
