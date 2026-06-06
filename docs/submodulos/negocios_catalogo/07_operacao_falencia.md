# Submódulo 8.7 — Operação e falência

Módulo pai: 8 — Negócios e Catálogo de Ativos
Referência: Documento mestre seção 11.

## Objetivo

Custos, obrigações, risco de prejuízo e encerramento.

## Estado atual

- Parcial funcional.
- property_types.csv funciona como catálogo inicial de construções.
- Negócios com maturação configurada já ajustam receita por maturidade e demanda regional.
- Comércio com `operation_regime` `day_business` ou `essential_business` já recebe caixa diariamente, em 1/30 da receita mensal recalculada. O ciclo mensal mantém a competência para impostos, custos e relatórios, mas não paga de novo a receita diária.
- Comércios, hotéis, pousadas e negócios até nível 3 já têm custo operacional agregado: utilidades + IPTU equivalem a 70% da base líquida de 1%, sem aluguel residencial.
- `BusinessOperationFlowProcessor` orquestra jogador/NPCs no fechamento mensal depois da atualização de receita/demanda e antes do financeiro do mês; `BusinessOperationProcessor` executa o check mensal de risco operacional por empreendimento.
- O risco usa `failure_risk`/`base_failure_risk`, fator de risco por localização, demanda, maturidade, estado visual e cobertura profissional.
- Status persistidos no ativo/lote: `stable`, `warning`, `critical` e `failed`, com rótulo legível, motivo, risco percentual e cobertura profissional.
- Falha operacional muda o ativo/lote para `degradado_abandonado`, zera a receita bruta do mês, preserva utilidades + IPTU como prejuízo operacional e emite eventos `business_operation_status_changed` e `business_operation_failed`.
- Profissional obrigatório ativo: ausência aumenta risco operacional; cobertura reduz risco e acelera maturação. A governança continua aplicando multa mensal por ausência quando o ativo exige contador/gerente.
- A aba Empreendimentos mostra risco, status e profissional. A Gazeta publica notícia quando ocorre falha operacional.
- Ainda não há operação complexa por estoque/turno, recuperação manual, leilão forçado ou falência jurídica completa.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Expandir operação por negócio para custos variáveis, profissionais, estoque simplificado, turnos e regimes além do comércio diário MVP.
- Expandir catálogo em categorias oficiais e calibrar modos de falha por categoria.
- Integrar falência operacional com recuperação, leilões forçados, reputação, crédito e penalidades.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
