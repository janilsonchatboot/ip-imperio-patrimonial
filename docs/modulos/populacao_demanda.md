# Módulo 6 — População, Demanda e Crescimento Urbano

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 9.

## Responsabilidade

Controlar população regional, ocupação, demanda comercial, serviços, empregos, fluxo e crescimento urbano.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | População regional | `01_populacao_regional.md` |
| 2 | Capacidade residencial | `02_capacidade_residencial.md` |
| 3 | Ocupação | `03_ocupacao.md` |
| 4 | Demanda comercial | `04_demanda_comercial.md` |
| 5 | Demanda por serviços | `05_demanda_servicos.md` |
| 6 | Crescimento urbano | `06_crescimento_urbano.md` |
| 7 | Mudança de vocação regional | `07_mudanca_vocacao.md` |

## Implementação atual

- Parcialmente implementado com `GameState` como orquestrador e domínio em `scripts/population/population_system.gd`, `regional_jobs.gd` e `regional_decay.gd`.
- Já existem fatores iniciais de demanda e turismo em `data/balance/neighborhoods.csv`.
- Capacidade UPT por lote já existe como base territorial.
- `GameState.regional_population` guarda resumo regional calculado.
- `GameState.recalculate_regional_population_demand()` calcula população, capacidade residencial, ocupação, demanda comercial, demanda de serviços, demanda setorial, turismo, logística, empregos, degradação, vocação dinâmica e score de crescimento urbano por bairro.
- Ao atingir 5.000 habitantes, o crescimento populacional aciona `CivicLandmarkProcessor` para criar três marcos cívicos no bairro: `Monumento da Biblia Crista`, `Igreja Crista da Cruz Vazia` e `Delegacia de Policiamento Imperial`.
- Esses marcos são persistidos em `civic_landmarks_built`, emitem evento `civic_landmark_built` e entram em `map.strategic_landmark_projects` como obra institucional do Império antes de aparecerem concluídos.
- Durante 60 dias eles aparecem no mapa como canteiro/equipe do Império; ao concluir, viram marco ativo, ganham ambientação visual conforme propósito e abrem popup informativo de local com história, origem, função urbana, efeito no bairro e evento relacionado; eles não entram na Central de Gestão.
- Mudança de estado visual em ativo construído recalcula a população regional, permitindo que degradação/interdição retirem o ativo da população ativa.
- As fórmulas usam `population_rules.csv`, `occupancy_rules.csv`, `demand_rules.csv`, `urban_growth_rules.csv`, `jobs_rules.csv` e `decay_rules.csv`.
- `PopulationSystem` separa UPT e demanda por setor em `service_sector_demand`, `tourism_demand_index`, `logistics_demand_index` e `dominant_demand_sector`.
- `GameState.recalculate_asset_revenues_from_regional_demand()` faz negócios comerciais, serviços profissionais e turismo renderem conforme demanda regional do seu setor.
- A vocação base de `neighborhoods.csv` é preservada em `base_regional_vocation`; a leitura dinâmica entra em `dynamic_regional_vocation` e pode emitir `regional_vocation_changed`.
- O snapshot/save inclui `map.regional_population`.
- O ciclo mensal recalcula o resumo regional e emite `regional_population_updated`.

## Pendências principais

- Calibrar pesos finos de demanda por setor, porte e saturação.
- Calibrar capacidade residencial por tipo/nível de imóvel.
- Integrar leitura de vocação/demanda com estratégias avançadas de NPCs, utilidades e recomendações de negócio.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
