# Submódulo 10.7 — Concessionárias

Módulo pai: 10 — Utilidades e Serviços Essenciais
Referência: Documento mestre seção 13.

## Objetivo

Empresas prestadoras e concessões raras.

## Estado atual

- Parcial funcional como ativo institucional e motor de mercado.
- As concessões disponíveis por leilão já recebem valor de mercado, lance mínimo, receita, custo e lucro mensal recalculados pelo retrato urbano atual.
- O cálculo usa prédios ativos, população, demanda comercial, empregos, renda dos ativos, carga separada por serviço e cobertura territorial por bairros. Assim, energia, água/saneamento, telecom, gás e coleta ficam mais valiosas conforme a área de atuação da companhia cresce.
- Cada concessão dinâmica carrega bairros atendidos, alvo de cobertura, carga do serviço, estimativa tarifária, custo operacional, margem, risco de falha e pressão de fiscalização. Esses campos ainda são leitura econômica; eventos de falha, multa e cassação ficam para a próxima camada.
- Cobertura inicial: energia 2 bairros, água/saneamento 2, telecom 3, gás 3 e coleta 2.
- As empresas começam como companhias controladas pelo Império e já ligadas a papéis da Bolsa Imperial (`ENIP3`, `AGUA3`, `CONE3`, `GASI3`, `COLE3`).
- Comprar papel é participação financeira; controlar a operação exige vencer leilão de concessão após cumprir nível Prata, reputação institucional mínima e estado legal regular.
- Já há decisão de design: utilidades são ativos estratégicos raros, caros e poderosos.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Evoluir a cobertura por bairro para rede territorial real por concessionária, bairro e lote.
- Criar novas companhias/papéis quando a expansão territorial justificar nova área de atuação.
- Transformar risco de falha e pressão de fiscalização em eventos, multas, exigências de investimento, renovação e cassação.
- Integrar infraestrutura com governança, leilões e NPC concessionário.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
