# Módulo 10 — Utilidades e Serviços Essenciais

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 13.

## Responsabilidade

Controlar energia, água, saneamento, internet/telecom, gás, coleta, concessionárias, tarifas, consumo e fiscalização.

## Submódulos oficiais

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

- Parcial como regra financeira agregada.
- Ainda não existe rede territorial ativa por concessionária, mas utilidades já entram no ciclo econômico mensal dos ativos.
- `UtilityServiceProcessor` centraliza carga, tarifa estimada, custo, margem, risco de falha, pressão de fiscalização e cobertura territorial por serviço.
- Em residenciais, utilidades + IPTU ficam limitados a 55% do aluguel-caixa líquido.
- Em comércios, hotéis, pousadas e negócios até nível 3, utilidades + IPTU formam custo fixo mensal equivalente a 70% da base líquida de 1% do custo de construção/aquisição, sem tratar comércio como aluguel residencial.
- O consumo urbano agora é separado por serviço para alimentar papéis e concessões: mais prédios, moradores, negócios, empregos e demanda elevam valor, receita e dividendos de energia, água/saneamento, telecom e serviços correlatos.
- Cada papel/concessão de utilidade possui área de atuação inicial por bairro: energia e água/saneamento cobrem 2 bairros; telecom e gás cobrem 3; coleta cobre 2 nesta primeira regra.
- A camada de mercado já estima carga, tarifa, custo, margem, risco de falha e pressão de fiscalização para energia, água, saneamento, telecom, gás e coleta.
- Já há decisão de design: utilidades são ativos estratégicos raros, caros e poderosos.

## Pendências principais

- Evoluir a cobertura territorial inicial para rede física real de energia, água, saneamento, telecom, gás e coleta por bairro/lote/concessionária.
- Criar novas companhias/papéis por serviço conforme novos blocos de bairros forem desbloqueados.
- Transformar risco de falha e pressão de fiscalização em eventos, multa, cassação/renovação e notícias.
- Integrar infraestrutura com governança, leilões e NPC concessionário.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
