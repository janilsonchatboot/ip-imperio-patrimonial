# Módulo 7 — Vocação Regional e Localização

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 10 e módulo oficial 7.

## Responsabilidade

Definir classes S/A/B/C/D e vocações por tipo de empreendimento, influenciando preço, renda, turismo, demanda e risco.

## Submódulos oficiais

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
- Bairros possuem classe, vocação base, zona, demanda, turismo e fatores de infraestrutura.
- Lotes herdam bairro, classe, vocação e zona; classe, demanda e UPT entram no preço do terreno.
- O Módulo 6 calcula `dynamic_regional_vocation` por crescimento, demanda, turismo, logística e degradação, preservando a vocação base.
- `scripts/core/location_vocation_fit_processor.gd` é a API interna do módulo para calcular compatibilidade entre lote/região e empreendimento.
- O score central retorna faixa `adequado`, `neutro` ou `ruim`, label de UI, motivo técnico, motivo legível, score, fatores moderados de receita, valorização e risco.
- `AssetRevenueProcessor` aplica o fator de localização em receita operacional comercial/turística e risco; renda mensal residencial não recebe esse multiplicador para preservar o reajuste anual de aluguel.
- `RealEstateValuationProcessor` aplica o fator moderado de localização na valorização de prédios.
- `NpcDecisionProcessor` usa o mesmo score de compatibilidade para escolher lote/construção em terrenos próprios e leilões públicos.
- O painel de lote mostra a adequação do empreendimento selecionado, incluindo fator de receita, valorização e motivo resumido.

## Pendências principais

- Integrar profissionais/consultores e dados de mercado como bônus de leitura territorial.
- Expandir a recomendação da UI para mostrar análise detalhada por classe, demanda, vocação e risco.
- Usar compatibilidade em desbloqueios, política urbana e eventos da Gazeta.
- Expandir estratégias avançadas de NPCs com leitura regional, rivalidade, alianças e memória de notícias.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
