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

- Não implementado como sistema ativo.
- Já existem fatores iniciais de demanda e turismo em data/balance/neighborhoods.csv.
- Capacidade UPT por lote já existe como base territorial.

## Pendências principais

- Criar estado populacional por bairro.
- Calcular ocupação residencial e demanda por tipo de negócio.
- Integrar demanda com renda, turismo, utilidades e crescimento urbano.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
