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

- Parcial.
- Bairros possuem classe, vocação, zona, demanda e fator turístico.
- Lotes já herdam bairro, classe, vocação e zona, e a classe já entra no preço do terreno.

## Pendências principais

- Aplicar vocação e classe na renda mensal, ocupação e recomendações de construção.
- Criar avaliação por tipo de empreendimento e profissionais de mercado.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
