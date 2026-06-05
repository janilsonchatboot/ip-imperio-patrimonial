# Submódulo 10.7 — Concessionárias

Módulo pai: 10 — Utilidades e Serviços Essenciais
Referência: Documento mestre seção 13.

## Objetivo

Empresas prestadoras e concessões raras.

## Estado atual

- Parcial funcional como ativo institucional e motor de mercado.
- As concessões disponíveis por leilão já recebem valor de mercado, lance mínimo, receita, custo e lucro mensal recalculados pelo retrato urbano atual.
- O cálculo usa prédios ativos, população, demanda comercial, empregos, renda dos ativos e carga separada por serviço. Assim, energia, água/saneamento, telecom, gás e coleta ficam mais valiosas conforme a cidade constrói casas, comércios, serviços e hotéis.
- Cada concessão dinâmica carrega carga do serviço, estimativa tarifária, custo operacional, margem, risco de falha e pressão de fiscalização. Esses campos ainda são leitura econômica; eventos de falha, multa e cassação ficam para a próxima camada.
- Já há decisão de design: utilidades são ativos estratégicos raros, caros e poderosos.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar rede territorial real por concessionária, bairro e lote.
- Transformar risco de falha e pressão de fiscalização em eventos, multas, exigências de investimento, renovação e cassação.
- Integrar infraestrutura com governança, leilões e NPC concessionário.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
