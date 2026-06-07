# Regras — Utilidades e Serviços Essenciais

Módulos relacionados: 10, 13, 15, 19 e 21.

## Regra central

Todo prédio, casa, negócio ou ativo construído paga utilidades.

Utilidades incluem:

- energia;
- água;
- saneamento;
- internet/telecom;
- gás;
- coleta;
- similares.

## Cálculo de custo

O custo depende de tipo, porte, nível, consumo, região, ocupação, eficiência e qualidade do serviço.

No MVP atual, utilidades são custo operacional mensal do ativo. IPTU foi separado como regra fiscal própria:

- Residenciais por salário: utilidades entram no bruto operacional; IPTU fica como conta/custo separado.
- Residenciais alugados cobram utilidades pelo consumo equivalente dos moradores contra a média esperada do imóvel. Se a média da casa é 2 moradores, 2 moradores mantêm a utilidade base, 3 aumentam 50% e 4 dobram a utilidade; o aluguel permanece pela regra própria do imóvel.
- Kitnets e condomínios residenciais seguem a mesma lógica por unidade/apartamento: unidades vazias não geram consumo de água, energia, telecom, gás ou coleta; unidade alugada com menos moradores pode ter utilidade menor sem reduzir o aluguel cheio da unidade.
- Comércios, hotéis, pousadas e negócios até nível 3: utilidades são custo operacional; IPTU não é comprimido nesse custo.
- IPTU residencial usa o valor de venda atual do imóvel, com alíquota anual de 0,6% dividida em 12 parcelas mensais. O valor é recalculado apenas na virada anual e fica fixo nas 12 parcelas daquele ano fiscal.

Quando o sistema completo de utilidades for implementado, esse agregado deve ser aberto em energia, água, saneamento, telecom, gás e coleta, preservando a régua econômica definida acima.

## Cobertura territorial

Serviços essenciais não cobrem a cidade inteira por padrão. Cada companhia/papel/concessão atua em uma área territorial limitada, inicialmente por bairro:

| Serviço | Cobertura inicial |
|---|---:|
| Energia | 2 bairros |
| Água/saneamento | 2 bairros |
| Internet/telecom | 3 bairros |
| Gás | 3 bairros |
| Coleta | 2 bairros |

Quando novos bairros forem desbloqueados e a carga urbana justificar expansão, novas companhias/papéis do mesmo serviço podem surgir para cobrir outro grupo de 2 ou 3 bairros. A regra atual já registra bairros atendidos, alvo de cobertura, carga, tarifa estimada, custo, margem, risco de falha e pressão de fiscalização.

## Empresas de utilidade

Empresas de utilidades são ativos estratégicos raros. Não podem ser abertas livremente como negócios comuns.

No início, as companhias de utilidade já existem sob controle do Império e seus papéis já podem existir na Bolsa Imperial. Comprar papéis representa participação financeira/minoritária e dividendos; controlar a concessão operacional exige vencer o leilão institucional quando o participante cumprir nível, reputação e estado legal.

Só podem ser adquiridas por:

- leilão/concessão;
- compra direta cara;
- participação societária, se existir.

Concessões exigem reputação limpa. Se o controlador sujar reputação, pode perder concessão.

Regra operacional atual:

- nível abaixo de Prata não abre concessão;
- reputação institucional abaixo de 20 bloqueia concessão;
- nível Ouro com reputação institucional a partir de 70 pode operar até 3 concessões;
- estado legal `notificado`, `restrito`, `bloqueado` ou `falido` pode bloquear concessões;
- o leilão de concessão começa com vendedor/controlador `imperio`;
- o ativo arrematado preserva `initial_controller_id = imperio`, `previous_controller_id = imperio`, ticker listado e novo `current_controller_id`.

## Duração

- Concessões principais duram cerca de 5 anos no tempo do jogo.
- Concessões menores podem durar cerca de 2 anos.

## Sinergia de propriedade

Se jogador ou NPC controla concessionária, recebe desconto nos próprios ativos:

| Concessão | Benefício sugerido |
|---|---:|
| Água | 15% no custo de água |
| Energia | 15% no custo de energia |
| Saneamento | 15% no saneamento |
| Gás | 15% no gás |
| Internet/telecom | 15% no telecom |

Desconto exige controle ou participação majoritária. Papéis minoritários geram dividendos, mas não desconto.
