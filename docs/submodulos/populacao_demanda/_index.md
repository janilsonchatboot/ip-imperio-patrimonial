# Submódulos — Módulo 6 — População, Demanda e Crescimento Urbano

Este índice organiza a documentação do Módulo 6 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar população regional, ocupação, demanda comercial, serviços, empregos, fluxo e crescimento urbano.

## Submódulos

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

- Parcialmente implementado com `GameState` como orquestrador e domínio em `scripts/population/`.
- Já existem fatores iniciais de demanda e turismo em `data/balance/neighborhoods.csv`.
- Capacidade UPT por lote já existe como base territorial.
- O estado `regional_population` agrega população, capacidade residencial, ocupação, demanda comercial, demanda de serviços, demanda setorial, turismo, logística, empregos, degradação, vocação dinâmica e score de crescimento por bairro.
- O recalculo inicial é derivado dos lotes, construções concluídas, categoria do ativo, classe de localização, demanda de mercado e fator turístico.
- O ciclo mensal dispara recalculo, evento `regional_population_updated` e, quando a leitura dinâmica muda, `regional_vocation_changed`.

## Pendências macro

- Calibrar fórmulas por tipo/nível de construção, porte, saturação e concorrência.
- Integrar vocação/demanda setorial com estratégias avançadas de NPCs, utilidades e recomendações de negócio.
- Ampliar notificações para mudanças relevantes de demanda setorial, não apenas população/crescimento.
