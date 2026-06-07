# Regras — Terrenos, Imóveis e Construções

Módulos relacionados: 3, 4, 5, 6, 7, 9, 10, 13, 14, 20 e 21.

## Numeração oficial

Terrenos, Imóveis e Construções é o **Módulo 4**. Estados Visuais dos Ativos é o **Módulo 5**.

O Documento Mestre detalha estados visuais dentro do tema de terrenos/construções, mas a taxonomia oficial separa os estados visuais como módulo irmão. A regra correta é: o Módulo 4 controla o estado econômico/operacional do ativo; o Módulo 5 representa visualmente esse estado.

## Regra central

Todos os terrenos iniciais pertencem ao Império e podem ser adquiridos por compra direta pelo valor cheio ou por leilão público imperial com lance inicial menor. A compra direta garante o lote sem disputa; o leilão reduz o preço inicial, mas expõe a compra à concorrência. Após a primeira venda, o terreno vira propriedade privada e passa a poder ser vendido diretamente, negociado por oferta ou disputado em leilão privado.

Cada construção deve possuir tipo, nível, custo, tempo de obra, UPT ocupada, capacidade, consumo de utilidades, manutenção, receita potencial, dependência de população/turismo/logística/infraestrutura, impacto regional e estado visual.

## Tipos de ativos físicos

| Categoria | Exemplos |
|---|---|
| Terrenos | terrenos vazios |
| Residenciais | casas, apartamentos, condomínios |
| Comerciais | lojas, restaurantes, mercados, hipermercados |
| Empresariais | prédios comerciais, concessionárias, oficinas |
| Turismo | pousadas e hotéis |
| Logística | galpões e centros de distribuição |
| Sociais | instituições sociais |
| Públicos/institucionais | órgãos, prédios públicos e instituições |
| Estratégicos | empresas de utilidades |
| Infraestrutura | aeroportos, portos, ferrovias e transporte estratégico |

## Propriedade e mercado

- Terrenos públicos pertencem ao Império.
- Terrenos públicos entram somente por leilão público.
- Depois da compra, viram propriedade privada.
- Ativo privado pode ser comprado pelo preço cheio pedido.
- Oferta abaixo do preço pedido pode abrir disputa privada.
- NPCs e jogador seguem as mesmas regras de caixa, limite e risco.

## Áreas bloqueadas

- Área bloqueada não libera terrenos.
- Ao desbloquear uma área, o Império anuncia poucos terrenos, idealmente 3.
- Os primeiros terrenos devem ser piores ou menos estratégicos.
- Terrenos melhores podem surgir por manifestação de interesse.
- Reputação e títulos podem gerar avisos especiais.

## UPT

UPT é a régua abstrata de ocupação territorial.

- construção de 1 UPT ocupa uma parcela básica;
- 2 UPT ocupa o dobro;
- 10 UPT ocupa dez vezes;
- percentual ocupado pode ser calculado por UPT ocupada / UPT total.

Referências de escala:

| Métrica | Referência |
|---|---:|
| Total de referência do mapa | 11.000 UPT |
| Território econômico/jogável | 70% a 78% |
| Infraestrutura, vias, parques, rios, pontes, órgãos e áreas técnicas | 22% a 30% |
| Lotes jogáveis estimados | 1.900 a 2.000 |
| Construções econômicas ativas no late game | 1.250 a 1.590 |
| População urbana final aproximada | 1.000.000 habitantes |
| Capacidade hoteleira máxima | 60.000 acomodações/quartos |
| Rotatividade turística anual | 2.000.000 turistas |

## Estados essenciais

| Estado | Função |
|---|---|
| Terreno vazio | sem construção; pode iniciar construção ou leilão |
| Obra em andamento | consome recursos e ainda não gera receita plena |
| Construção concluída/ativa | ativo operacional e gerador de renda |
| Reformada/ampliada/premium | maior valor, renda, atratividade e reputação |
| Abandonado/fechado/degradado | reduz valor, renda e atratividade regional |
| Em leilão/interditado/recuperação | ativo em disputa, bloqueio ou execução |

Esses estados devem afetar mapa, renda, manutenção, leilões, decadência regional, notificações, governança e Gazeta.

## População, demanda e vocação

- Habitação atrai população.
- População cria demanda por comércio e serviços.
- Comércio e serviços geram renda, emprego e fluxo.
- Infraestrutura melhora a região.
- Regiões amadurecidas permitem negócios maiores.
- Negócios em área sem população não devem gerar boa renda, exceto logística, turismo, digital ou demanda externa.

Regiões podem evoluir para residencial, mista, comercial, turística, empresarial, polo logístico ou polo premium. Também podem degradar por falência, abandono, vacância, queda de fluxo, turismo fraco, serviços ruins ou problemas institucionais.

## Localização

Cada terreno ou região pode receber classe `S`, `A`, `B`, `C` ou `D` por tipo de empreendimento.

A análise deve considerar população, renda média, fluxo, turismo, praia/atrativo, infraestrutura, transporte, concorrência, vocação, serviços essenciais, logística, potencial de crescimento e risco de degradação.

## Hotéis

Hotel depende fortemente de localização turística. Hotel longe de atrativos pode existir, mas tende a ter baixa ocupação.

Referências:

- hotel 4 estrelas: cerca de 240 quartos;
- média de 4 pessoas por quarto;
- capacidade aproximada de 960 hóspedes;
- hotéis 1, 2 e 3 estrelas devem ter capacidade menor;
- hotel 5 estrelas deve ter capacidade maior ou diária maior.

## Utilidades

Todo prédio, casa, negócio ou ativo construído paga utilidades:

- energia;
- água;
- saneamento;
- internet/telecom;
- gás;
- coleta;
- serviços similares.

Consumo varia por tipo, porte, nível, ocupação, região, eficiência e qualidade do serviço.

## Precificação, aluguel e depreciação

- Ativos que geram lucro usam como referência: valor de venda = lucro anual líquido x 5.
- Imóveis usam fórmula de aluguel do próprio tipo: casa simples, kitnets e condomínios simples são ancorados no salário mínimo base; outros imóveis ainda podem usar base mensal de catálogo enquanto não tiverem fórmula específica.
- O bruto operacional residencial por salário soma aluguel-caixa líquido, utilidades repassadas e IPTU como custo fiscal do proprietário.
- IPTU residencial é anual sobre o valor de venda atual e parcelado mensalmente: 0,6% ao ano dividido por 12. O valor de venda já soma terreno + construção + valorização ou desvalorização do bairro/área. Comerciais, turismo, hotelaria e negócios usam 2,0%, 2,5% e 3,0% ao ano por faixa de bairro. O cálculo é refeito na virada de ano e a parcela mensal fica fixa pelos 12 meses seguintes.
- Utilidades não comprimem mais o IPTU. Comércios, hotéis, pousadas e negócios mantêm utilidades operacionais próprias, mas o IPTU segue a regra fiscal por valor do ativo.
- Hotéis, pousadas e imóveis sensíveis a turismo usam essa base de 1%, mas têm renda efetiva ajustada por ocupação, sazonalidade, demanda e gestão.
- Hotéis, condomínios e prédios com várias unidades usam cálculo próprio com unidades, ocupação, diária/aluguel, custos, vacância, sazonalidade, lucro líquido, localização e gestão.
- Valorização/desvalorização patrimonial deve seguir principalmente o bairro: `urban_growth_score` valoriza e `decay_score` desvaloriza. População, ocupação, demanda e empregos podem explicar receita, ocupação, risco e vocação, mas não devem inflar o valor de mercado sozinhos.
- NPCs podem pedir 10% a 20% acima do valor justo; ativos estratégicos podem ter sobrepreço maior.
- Depreciação considera queda populacional, má gestão, degradação, vacância, abandono, queda regional e custo de recuperação.

## Entidades recomendadas

### LandPlot

- `id`;
- `region_id`;
- `owner_id`;
- `ownership_status`;
- `upt_size`;
- `location_class`;
- `recommended_vocation`;
- `fair_value`;
- `asking_price`;
- `allowed_buildings`;
- `current_building_id`;
- `auction_id`.

### BuildingAsset

- `id`;
- `plot_id`;
- `owner_id`;
- `asset_type`;
- `level`;
- `visual_state`;
- `upt_used`;
- `fair_value`;
- `asking_price`;
- `construction_cost`;
- `construction_days_total`;
- `construction_days_remaining`;
- `construction_days`;
- `fast_track_cost_multiplier`;
- `fast_track_day_factor`;
- `max_construction_crews`;
- `monthly_revenue`;
- `monthly_cost`;
- `net_profit`;
- `occupancy`;
- `maintenance_status`;
- `utility_consumption`;
- `required_professionals`;
- `bank_debt_id`;
- `bankruptcy_risk`.

### ConstructionRule

- `asset_type`;
- `level`;
- `build_cost`;
- `build_time_days`;
- `upt_required`;
- `base_capacity`;
- `base_revenue`;
- `base_cost`;
- `utility_profile`;
- `maintenance_cost`;
- `required_professionals`;
- `allowed_regions`;
- `location_sensitivity`.

## Situação atual no código

- `GameState.purchase_lot()` transfere lote, desconta caixa, registra ativo de terreno e extrato.
- `GameState.construct_on_lot()` valida dono, UPT, caixa e tipo de construção, registra ativo de construção e extrato.
- `GameState.start_construction_on_lot()` inicia obra em andamento com prazo, reserva UPT e desconta caixa.
- `GameState.fast_track_construction_on_lot()` acelera obra em andamento mediante pagamento, reduzindo apenas o prazo restante da obra selecionada.
- `GameState.advance_day()` reduz `construction_days_remaining` e conclui obras ao chegar a zero.
- O prazo normal de cada construção vem de `property_types.csv` (`construction_days`). Se o campo não existir, `ConstructionProcessor` usa fallback `upt_cost * 7`.
- A régua ativa define obra simples a partir de 60 dias de jogo e aumenta conforme porte, UPT e complexidade do ativo. Avançar o calendário reduz o prazo normalmente; concluir antes do prazo normal exige aceleração paga.
- A aceleração usa `building_cost * (fast_track_cost_multiplier - 1)` como custo extra, reduz o prazo para `ceil(construction_days_remaining * fast_track_day_factor)` e respeita `max_construction_crews`.
- NPCs não aceleram calendário, mas podem pagar aceleração pela mesma regra quando a decisão estratégica considerar caixa, perfil e pressão de prazo.
- `Participant.assets` já funciona como carteira inicial de ativos físicos.
- `property_types.csv` define catálogo inicial com custo, valor, renda, custo mensal, sensibilidade turística e UPT.
- `property_types.csv.visual_height` define escala visual simplificada no mapa. Pequenos ativos devem permanecer baixos: casa simples como casa térrea, loja pequena como loja térrea, mercado de bairro como volume baixo/médio e kitnets como prédios baixos compactos.
- `property_types.csv.residential_capacity` é a capacidade populacional preferencial. Casa simples custa R$ 60.000 para construir, fica ancorada em aluguel-caixa líquido de 30% do salário mínimo base do ano e funciona como base de utilidade residencial média: R$ 270/mês. Como já acompanha o salário base anual, a casa simples não entra na valorização anual comum dos aluguéis. Kitnets têm 2 moradores por unidade e três tamanhos iniciais: `kitnet_1_andar` com 2 unidades, 4 moradores e obra de R$ 50.000; `kitnet_2_andares` com 4 unidades, 8 moradores e obra de R$ 100.000; `kitnet_simples` com 3 andares, 6 unidades, 12 moradores e obra de R$ 150.000. Casa simples fica no intervalo residencial de 2 a 6 pessoas.
- A reforma de kitnet é vertical no mesmo lote: `kitnet_1_andar` pode virar `kitnet_2_andares` ou `kitnet_simples` diretamente, e `kitnet_2_andares` pode virar `kitnet_simples`. Essa reforma não ocupa nem reserva terreno adicional, porque sobe no mesmo lote micro. O custo da reforma é a diferença direta entre os custos de obra: 1->2 custa R$ 50.000, 2->3 custa R$ 50.000 e 1->3 direta custa R$ 100.000.
- O aluguel-caixa líquido das kitnets não usa a valorização anual comum dos aluguéis. Ele é calculado por unidades alugadas inteiras: `unidades_alugadas * 27% do salário mínimo base do ano`. Como cada unidade comporta 2 pessoas, uma kitnet de 6 unidades com 100% de ocupação gera `6 * 27% * salário mínimo`, com 50% de ocupação gera `3 * 27% * salário mínimo`. Se houver 1 morador em uma kitnet, conta como 1 unidade alugada para aluguel, não meia unidade. O salário mínimo base parte de R$ 1.621,00 no Ano 1 e cresce 8% ao ano. O bruto da kitnet é esse aluguel líquido mais utilidades repassadas; IPTU permanece como conta/custo separado, não como parte do bruto da kitnet. As utilidades seguem consumo equivalente por moradores: unidade vaga não consome, unidade com menos moradores pode ter utilidade menor e unidade acima da média aumenta proporcionalmente.
- Condomínios simples ocupam 2 lotes micro e têm 4 apartamentos por andar. A escala inicial é `condominio_4_andares` com 16 apartamentos e 48 moradores médios, `condominio_8_andares` com 32 apartamentos e 96 moradores médios, e `condominio_10_andares` com 40 apartamentos e 120 moradores médios. Cada apartamento usa média de 3 moradores para cálculo de ocupação, admitindo variação de 2 a 4 pessoas.
- A reforma de condomínio simples também é vertical: 4 andares pode virar 8 ou 10 andares diretamente, e 8 andares pode virar 10 andares. A reforma reutiliza os mesmos 2 lotes já anexados e custa a diferença direta entre os custos de obra.
- O aluguel-caixa líquido do condomínio simples é `apartamentos alugados * 52% do salário mínimo base do ano`. Ele também não usa a valorização anual comum dos aluguéis, pois acompanha o reajuste anual do salário base. O bruto soma esse aluguel líquido às utilidades repassadas; IPTU permanece separado. Cada apartamento alugado conta inteiro para aluguel mesmo com menos moradores; utilidades acompanham consumo equivalente por moradores, reduzindo abaixo da média e aumentando acima da média. Unidades ou apartamentos vagos não geram utilidade.
- `upt.csv` define lotes e capacidade UPT.
- O mapa já persiste lotes, status, dono e construção básica.

## Pendências de calibração

- venda de ativos;
- reforma e expansão;
- etapas visuais e riscos da obra em andamento;
- manutenção e degradação;
- interdição e recuperação;
- negociação privada;
- capacidades por tipo;
- consumo de utilidades por tipo;
- profissionais exigidos por porte;
- impacto regional e sinergia entre ativos próximos.
