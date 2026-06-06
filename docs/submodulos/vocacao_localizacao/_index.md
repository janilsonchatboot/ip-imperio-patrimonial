# Submódulos — Módulo 7 — Vocação Regional e Localização

Este índice organiza a documentação do Módulo 7 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Definir classes S/A/B/C/D e vocações por tipo de empreendimento, influenciando preço, renda, turismo, demanda e risco.

## Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Classes S, A, B, C e D | `01_classes_localizacao.md` |
| 2 | Vocação residencial | `02_vocacao_residencial.md` |
| 3 | Vocação comercial | `03_vocacao_comercial.md` |
| 4 | Vocação turística | `04_vocacao_turistica.md` |
| 5 | Vocação logística | `05_vocacao_logistica.md` |
| 6 | Critérios de avaliação regional | `06_criterios_avaliacao.md` |
| 7 | Impacto de profissionais e dados de mercado | `07_profissionais_dados_mercado.md` |

## Implementação atual

- Parcial funcional.
- Bairros possuem classe, vocação base, zona, demanda e fator turístico; lotes herdam esses dados e usam classe/demanda/UPT no preço.
- O Módulo 6 calcula `dynamic_regional_vocation`, preservando a vocação base em `base_regional_vocation`.
- `LocationVocationFitProcessor` centraliza a compatibilidade lote/região x empreendimento e retorna score, faixa, label, motivo técnico, motivo legível e fatores de receita, valorização e risco.
- Receita operacional comercial/turística, valorização imobiliária, risco do ativo, painel de lote e decisão simples de NPC já consomem o mesmo score; o painel de lote exibe a adequação e o motivo resumido.

## Pendências macro

- Expandir a UI para análise detalhada por componente do score.
- Integrar profissionais, consultorias e dados de mercado.
- Usar compatibilidade em desbloqueios, Gazeta e estratégias avançadas de NPCs.
