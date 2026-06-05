# Regras — População, Demanda e Crescimento Urbano

Fonte principal: `01_documentacao/REGRAS_GERAIS_IP.md`
Módulo oficial: 6 — População, Demanda e Crescimento Urbano

## Regra central

Habitação cria capacidade residencial. Capacidade residencial permite ocupação. População ocupada gera demanda comercial e demanda por serviços. Demanda sustenta renda de comércio, empregos, fluxo e crescimento urbano.

Sem população suficiente, negócios comuns não devem alcançar renda máxima. Exceções futuras: turismo, logística, serviços digitais e demanda externa.

## Dados de balanceamento

O MVP usa tabelas simples:

- `data/balance/population_rules.csv`
- `data/balance/occupancy_rules.csv`
- `data/balance/demand_rules.csv`
- `data/balance/urban_growth_rules.csv`

Essas tabelas também são espelhadas em `02_godot_project/ip---imperio-patrimonial/data/balance/`.

## Estado regional mínimo

Cada bairro deve expor:

- população atual;
- capacidade residencial;
- taxa de ocupação;
- demanda comercial;
- demanda por serviços;
- UPT residencial, comercial e turística ativa;
- score de crescimento urbano;
- vocação regional atual.

No código atual, esse resumo fica em `GameState.regional_population`.

## Implementação MVP atual

`GameState.recalculate_regional_population_demand()` calcula o resumo regional a partir dos lotes, construções, categoria do ativo, classe de localização, demanda de mercado, fator turístico e estado visual.

Ativos degradados, interditados ou bloqueados não contam como população ativa.

`GameState.recalculate_asset_revenues_from_regional_demand()` ajusta a receita mensal equivalente de negócios comerciais comuns usando o índice de demanda comercial do bairro. Para comércios com venda diária, essa receita equivalente é a base de cálculo, mas a entrada de caixa ocorre diariamente em `GameState.advance_day()` via `AssetRevenueProcessor`. Residenciais continuam usando aluguel base e turismo será calibrado no módulo próprio.

O snapshot salva `map.regional_population`.

O ciclo mensal recalcula o resumo e emite `regional_population_updated`.

## Fórmulas iniciais

Capacidade residencial:

```text
capacidade_residencial = unidades_estimadas * pessoas_por_unidade * UPT_ocupada
```

Ocupação residencial:

```text
ocupacao = capacidade_residencial * fator_demanda * fator_classe * fator_estado_visual
```

Demanda comercial:

```text
demanda_comercial = demanda_base + populacao / divisor + UPT_turistica * fator_turismo * peso_turismo
```

Demanda por serviços:

```text
demanda_servicos = demanda_base + populacao / divisor + UPT_comercial * peso_comercial
```

Score de crescimento urbano:

```text
crescimento = populacao * peso_populacao
            + predios_ativos * peso_predios
            + UPT_comercial * peso_comercial
            + UPT_turistica * peso_turismo
```

## Pendências

- Fazer população crescer mensalmente de forma gradual.
- Expandir renda variável para serviços, turismo, logística e maturação de negócios.
- Criar empregos e fluxo regional.
- Criar degradação e recuperação regional.
- Fazer mudança de vocação afetar preço, renda, NPCs e Gazeta.
