# Submódulos — Módulo 10 — Utilidades e Serviços Essenciais

Este índice organiza a documentação do Módulo 10 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar energia, água, saneamento, internet/telecom, gás, coleta, concessionárias, tarifas, consumo e fiscalização.

## Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Energia | `01_energia.md` |
| 2 | Água | `02_agua.md` |
| 3 | Saneamento | `03_saneamento.md` |
| 4 | Internet/telecom | `04_internet_telecom.md` |
| 5 | Gás | `05_gas.md` |
| 6 | Coleta | `06_coleta.md` |
| 7 | Concessionárias | `07_concessionarias.md` |
| 8 | Tarifas, consumo e fiscalização | `08_tarifas_consumo_fiscalizacao.md` |

## Implementação atual

- Parcial funcional.
- `UtilityServiceProcessor` calcula carga urbana separada por energia, água, saneamento, telecom, gás e coleta.
- Papéis e concessões de utilidade recebem cobertura territorial inicial por 2 ou 3 bairros conforme o serviço.
- A leitura atual ainda alimenta mercado, concessões e relatórios; o boleto mensal do ativo segue agregado como `utility`.
- Já há decisão de design: utilidades são ativos estratégicos raros, caros e poderosos.

## Pendências macro

- Abrir o boleto agregado em contas separadas por serviço.
- Evoluir a cobertura por bairro para rede física por lote/concessionária.
- Criar novas companhias/papéis conforme novos bairros forem desbloqueados.
- Criar eventos de fiscalização e falhas de serviço.
- Integrar infraestrutura com governança, leilões e NPC concessionário.
