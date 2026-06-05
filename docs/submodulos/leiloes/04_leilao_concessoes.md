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

- Parcial funcional em MVP.
- Limites operacionais e checagem de concessão existem no módulo de participantes.
- `Participant.can_start_operation(OPERATION_CONCESSION)` bloqueia participantes sem nível/reputação institucional suficiente.
- `AuctionProcessor.get_concession_catalog()` expõe um catálogo inicial com energia urbana, água/saneamento, telecom urbana, gás urbano e coleta urbana.
- `AuctionProcessor.start_concession_auction()` cria leilão institucional com prazo de 7 dias, lance mínimo, valor de referência, serviço e prazo contratual.
- `GameState.start_concession_auction(concession_id, requested_by)` valida elegibilidade do participante e limite operacional antes de abrir o leilão.
- `GameState.place_auction_bid()` delega ao `AuctionFlowProcessor` a regra de operação de concessão quando o leilão é institucional.
- `GameState.finalize_auction()` só fecha a concessão após `days_remaining <= 0`; ao vencer, delega ao `AuctionFlowProcessor` a criação do ativo de concessão no participante com prazo, receita, custo, valor de mercado, preço pago e transação.
- `AuctionsPanel` possui ação MVP para abrir a próxima concessão disponível e lista o leilão institucional junto dos leilões ativos.
- Ao abrir uma concessão MVP, `AuctionsPanel` abre automaticamente `AuctionDetailDialog`, um popup central em modo paisagem com lance mínimo, próximo lance, valor de mercado, prazo do leilão, prazo contratual, receita bruta mensal, custo operacional, lucro líquido mensal/anual, lucro projetado no contrato e ROI estimado.
- A ficha de concessão é leitura de decisão: não executa regra econômica e consulta `GameState`/`AuctionProcessor` apenas para montar os dados visuais.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Migrar catálogo inicial de concessões para dados oficiais.
- Evoluir a entidade de concessão com controlador, obrigações, fiscalização, SLA e estado regulatório.
- Criar renovação, perda, cassação e retorno ao leilão.
- Integrar NPC concessionário, utilidades, governança, notificações, Gazeta e painel dedicado de acompanhamento pós-arremate.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
