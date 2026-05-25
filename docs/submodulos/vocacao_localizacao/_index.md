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

- Parcial.
- Bairros possuem classe, vocação, zona, demanda e fator turístico.
- Lotes já herdam bairro, classe, vocação e zona, e a classe já entra no preço do terreno.

## Pendências macro

- Aplicar vocação e classe na renda mensal, ocupação e recomendações de construção.
- Criar avaliação por tipo de empreendimento e profissionais de mercado.
