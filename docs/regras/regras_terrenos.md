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
- Todos os imóveis usam aluguel-caixa base mensal perto de 1% do custo de construção ou aquisição do ativo.
- O preço final cobrado do inquilino residencial soma o aluguel-caixa, utilidades e IPTU; utilidades e IPTU depois aparecem como contas pendentes do proprietário.
- Utilidades + IPTU do ativo não podem ultrapassar 55% do aluguel-caixa líquido em imóveis residenciais.
- Comércios, hotéis, pousadas e negócios até nível 3 não usam aluguel residencial; usam custo fixo mensal de utilidades + IPTU equivalente a 70% da base líquida (`custo_de_construcao_ou_aquisicao * 1%`), ajustada por demanda/sazonalidade quando aplicável.
- Hotéis, pousadas e imóveis sensíveis a turismo usam essa base de 1%, mas têm renda efetiva ajustada por ocupação, sazonalidade, demanda e gestão.
- Hotéis, condomínios e prédios com várias unidades usam cálculo próprio com unidades, ocupação, diária/aluguel, custos, vacância, sazonalidade, lucro líquido, localização e gestão.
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
