# Submódulo 13.4 — Leilão de concessões

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Disputa por serviços essenciais e ativos regulados.

## Regras oficiais

- Leilões de concessões são institucionais e exigem reputação limpa.
- Concessões incluem água, energia, saneamento, internet/telecom, gás, coleta, transporte e outros serviços essenciais.
- Empresas de utilidades são ativos estratégicos raros, caros e regulados.
- Concessões principais duram cerca de 5 anos no tempo do jogo.
- Concessões menores ou temporárias duram cerca de 2 anos.
- Ao final do prazo, a concessão pode voltar a leilão.
- Reputação suja pode causar perda de concessão, bloqueio de renovação e impedimento em novos leilões institucionais.
- Concessão não é propriedade comum: exige gestão, fiscalização e obrigações de serviço.

## Estado atual

- Não implementado como sistema ativo.
- Limites operacionais e checagem de concessão já existem no módulo de participantes.
- `Participant.can_start_operation(OPERATION_CONCESSION)` bloqueia participantes sem nível/reputação institucional suficiente.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar entidade de concessão com prazo, serviço, controlador, obrigações e estado regulatório.
- Criar leilão institucional de concessão usando reputação limpa como requisito.
- Criar renovação, perda, cassação e retorno ao leilão.
- Integrar NPC concessionário, utilidades, governança, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
