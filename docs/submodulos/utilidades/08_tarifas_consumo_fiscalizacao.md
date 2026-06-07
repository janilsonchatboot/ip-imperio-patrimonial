# Submódulo 10.8 — Tarifas, consumo e fiscalização

Módulo pai: 10 — Utilidades e Serviços Essenciais
Referência: Documento mestre seção 13.

## Objetivo

Cálculo de conta, auditoria e sanções.

## Estado atual

- Parcial como agregado financeiro mensal.
- Utilidades já entram nas contas mensais dos ativos junto com IPTU.
- Residenciais têm utilidades + IPTU limitados a 55% do aluguel-caixa líquido.
- Comércios, hotéis, pousadas e negócios até nível 3 têm utilidades + IPTU como custo fixo mensal de 70% da base líquida de 1%, sem aluguel residencial.
- A leitura de mercado já separa carga econômica por energia, água, saneamento, telecom, gás e coleta, com estimativa de tarifa, custo, margem, risco de falha e pressão de fiscalização para papéis e concessões.
- A leitura também registra cobertura territorial por serviço: energia 2 bairros, água/saneamento 2, telecom 3, gás 3 e coleta 2 nesta primeira etapa.
- Já há decisão de design: utilidades são ativos estratégicos raros, caros e poderosos.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Aplicar as tarifas separadas no boleto operacional real de cada ativo, não apenas na leitura de mercado.
- Criar consumo persistido por prédio, casa, hotel e negócio.
- Criar novas companhias/papéis quando bairros desbloqueados excederem a área de atuação atual.
- Transformar fiscalização e falhas de serviço em eventos econômicos, multa, melhoria obrigatória, renovação e cassação.
- Integrar infraestrutura com governança, leilões e NPC concessionário.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
