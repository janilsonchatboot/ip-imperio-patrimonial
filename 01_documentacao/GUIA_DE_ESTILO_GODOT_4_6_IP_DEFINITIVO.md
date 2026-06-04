# Guia de Estilo Definitivo — IP: Império Patrimonial

> **Projeto:** IP — Império Patrimonial  
> **Engine:** Godot Engine 4.6.x  
> **Linguagem:** GDScript com tipagem rígida  
> **Status:** Diretriz técnica e visual oficial para código, UI e mundo visual  
> **Última atualização:** 27/05/2026  
> **Aplicação:** Godot, documentação, IAs de código, testes, UIManager e Mundo Visual

---

## 1. Propósito do Documento

Este guia define os padrões oficiais de desenvolvimento, arquitetura, organização de código, interface gráfica e apresentação visual do mundo para o projeto **IP — Império Patrimonial**.

O objetivo é garantir que o projeto evolua com:

- consistência técnica;
- organização visual;
- manutenibilidade;
- escalabilidade;
- clareza para IAs de código;
- separação correta entre regras de jogo, interface e mundo visual;
- experiência de jogador compreensível e apresentável.

Este documento complementa, mas não substitui:

1. `01_documentacao/CONTEXTO_PARA_IA.md`
2. `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`
3. `11_modulos/MODULOS_OFICIAIS_IP.md`
4. `01_documentacao/REGRAS_GERAIS_IP.md`

---

## 2. Princípios Fundamentais de Desenvolvimento

O desenvolvimento do IP segue cinco pilares obrigatórios.

### 2.1. Tipagem rígida

Todo código GDScript deve ser estaticamente tipado sempre que possível.

```gdscript
var current_cash: float = 0.0
func calculate_tax(value: float, rate: float) -> float:
    return value * rate
```

Evitar inferência a partir de `Variant`, especialmente com `Dictionary.get()`.

```gdscript
# Incorreto
var amount := data.get("amount", 0.0)

# Correto
var amount: float = float(data.get("amount", 0.0))
```

### 2.2. Arquitetura modular

Toda lógica de domínio deve ficar fora da interface e fora da Scene Tree sempre que possível.

Módulos de regra devem preferencialmente usar:

```gdscript
extends RefCounted
class_name NomeDoModulo

static func calcular(dados: Dictionary) -> Dictionary:
    return {}
```

### 2.3. GameState como orquestrador fino

`GameState.gd` é orquestrador, não depósito de lógica.

Pode:

- guardar estado global;
- chamar módulos especializados;
- aplicar resultados no estado global;
- expor métodos públicos para UI e sistemas;
- emitir eventos pelo `EventBus`.

Não pode:

- conter fórmulas extensas;
- concentrar regras de domínio;
- decidir layout de UI;
- renderizar elementos visuais;
- controlar aparência de mapa, pessoas, veículos ou painéis.

Fluxo oficial:

```text
UI / NPC / Sistema
→ chama método público do GameState
→ GameState chama módulo especializado
→ módulo calcula/valida regra
→ GameState aplica resultado
→ GameState emite evento
→ UI, Gazeta, NotificationManager e Mundo Visual reagem
```

### 2.4. Comunicação desacoplada via EventBus

Sistemas distantes não devem depender diretamente uns dos outros.

Usar `EventBus` para:

- mudanças de dia/mês/ano;
- compra de lote;
- início/fim de leilão;
- construção iniciada/concluída;
- contas geradas/pagas;
- multas e governança;
- notícias da Gazeta;
- atualização regional;
- eventos visuais urbanos.

### 2.5. Dados externos quando fizer sentido

Regras e catálogos devem usar CSV/JSON quando forem dados de balanceamento ou catálogo.

Exemplos:

```text
data/balance/
data/npcs/
data/participants/
data/visual/
```

Evitar valores hardcoded para regras que serão calibradas.

---

## 3. Padrões de Código GDScript

### 3.1. Nomenclatura

| Elemento | Padrão | Exemplo |
|---|---|---|
| Arquivos `.gd` / `.tscn` | `snake_case` | `main_hud.gd`, `event_bus.gd` |
| Classes `class_name` | `PascalCase` | `class_name Participant` |
| Funções | `snake_case` | `calculate_tax()` |
| Variáveis | `snake_case` | `current_cash` |
| Variáveis privadas | `_snake_case` | `_active_panel_id` |
| Constantes | `SCREAMING_SNAKE_CASE` | `MAX_VISIBLE_TOASTS` |
| Sinais | `snake_case`, preferencialmente no passado | `cash_changed(new_amount)` |
| Enums | `PascalCase` / valores `SCREAMING_SNAKE_CASE` | `enum State { IDLE, BUSY }` |

### 3.2. Ordem interna dos arquivos

Todo script deve seguir esta ordem:

1. `class_name` e `extends`
2. `signals`
3. `enums`
4. `constants`
5. `@export` variables
6. variáveis públicas
7. variáveis privadas com `_`
8. `@onready` variables
9. funções virtuais: `_init`, `_ready`, `_process`, `_exit_tree`
10. funções públicas
11. funções privadas/auxiliares

### 3.3. Documentação interna

Usar `##` para funções importantes.

```gdscript
## Calcula o valor mensal estimado de imposto sobre um ativo.
## [param asset_value] Valor de mercado do ativo.
## [param rate] Alíquota aplicada.
static func calculate_property_tax(asset_value: float, rate: float) -> float:
    return asset_value * rate
```

---

## 4. Arquitetura Geral do Projeto

### 4.1. Separação por camadas

```text
Domínio / Regras
├── EconomyProcessor
├── AuctionProcessor
├── GovernanceProcessor
├── PopulationSystem
├── RegionalJobs
├── RegionalDecay
├── AssetRevenueProcessor
└── Participant

Estado / Orquestração
└── GameState

Comunicação
└── EventBus

Interface Gráfica
├── UIManager
├── TopBar
├── LeftDock
├── RightDock
├── BottomStatusBar
├── ModalLayer
└── ToastLayer

Mundo Visual
├── WorldViewManager
├── LotVisualController
├── BuildingVisualResolver
├── VisualPopulationManager
├── VehicleVisualManager
└── WorldEventVisualizer
```

### 4.2. Participantes

Jogador e NPCs devem usar a mesma entidade-base `Participant`.

Personalidade, eficiência e estratégia alteram comportamento, prioridade e risco, mas não devem permitir que NPCs ignorem regras fundamentais.

---

## 5. Estrutura Real de Diretórios

### 5.1. Raiz do repositório

```text
IP-Imperio-Patrimonial/
├── 01_documentacao/
├── 02_godot_project/
│   └── ip---imperio-patrimonial/
├── data/
├── docs/
├── spec/
├── tests/
├── scripts/
├── PAINEL_IP.md
├── README.md
└── requirements.txt
```

### 5.2. Raiz do projeto Godot

Dentro de:

```text
02_godot_project/ip---imperio-patrimonial/
```

A estrutura recomendada é:

```text
res://
├── autoload/
├── addons/
├── assets/
├── data/
├── scenes/
│   ├── ui/
│   ├── map/
│   └── core/
├── scripts/
│   ├── core/
│   ├── participants/
│   ├── population/
│   ├── ui/
│   ├── world/
│   ├── map/
│   ├── gazeta/
│   └── main/
├── tests/
└── themes/
```

---

# 6. Módulo 22A — Interface Gráfica / UIManager

## 6.1. Responsabilidade

O **Módulo 22A** controla toda a interface gráfica sobre a tela:

- HUD;
- topbar;
- painéis laterais;
- abas;
- menus;
- janelas;
- modais;
- notificações toast;
- Gazeta visual;
- statusbar;
- tooltips;
- estado visual da UI.

## 6.2. Regra central

```text
Nenhum painel deve abrir, fechar, focar, reposicionar, sobrepor ou controlar outro painel diretamente.
Toda navegação visual deve passar pelo UIManager.
```

## 6.3. Layout oficial da UI

A interface principal do IP deve seguir o layout:

```text
┌──────────────────────────────────────────────────────┐
│ TopBar: caixa, patrimônio, renda, reputação, data     │
├──────────────┬────────────────────────┬──────────────┤
│ LeftDock     │                        │ RightDock    │
│ Lote         │        MAPA            │ Região       │
│ Contas       │                        │ Gazeta       │
│ Extrato      │                        │ NPCs         │
│ Carteira     │                        │ Leilões      │
├──────────────┴────────────────────────┴──────────────┤
│ BottomStatusBar: estado legal, alertas, NPCs, resumo  │
└──────────────────────────────────────────────────────┘
```

Camadas auxiliares:

```text
ToastLayer
ModalLayer
TooltipLayer
```

## 6.4. Estrutura recomendada

```text
scripts/ui/
├── core/
│   ├── ui_manager.gd
│   ├── panel_registry.gd
│   ├── panel_state.gd
│   ├── dock_manager.gd
│   └── ui_layout.gd
├── layout/
│   ├── top_bar.gd
│   ├── left_dock.gd
│   ├── right_dock.gd
│   ├── bottom_status_bar.gd
│   ├── modal_layer.gd
│   └── toast_layer.gd
├── panels/
│   ├── lot_info_panel.gd
│   ├── bills_panel.gd
│   ├── financial_statement_panel.gd
│   ├── portfolio_panel.gd
│   ├── regional_info_panel.gd
│   ├── gazeta_panel.gd
│   ├── npc_panel.gd
│   └── auctions_panel.gd
├── viewmodels/
│   ├── lot_panel_view_model.gd
│   ├── bills_view_model.gd
│   ├── financial_statement_view_model.gd
│   ├── portfolio_view_model.gd
│   ├── regional_view_model.gd
│   ├── gazeta_view_model.gd
│   ├── npc_view_model.gd
│   └── auctions_view_model.gd
└── components/
    ├── panel_tab.gd
    ├── money_label.gd
    ├── status_badge.gd
    ├── icon_button.gd
    └── confirm_modal.gd
```

## 6.5. UIManager

`UIManager` é o controlador central da interface.

API mínima:

```gdscript
func open_left_panel(panel_id: String, context: Dictionary = {}) -> void:
    pass

func open_right_panel(panel_id: String, context: Dictionary = {}) -> void:
    pass

func close_panel(panel_id: String) -> void:
    pass

func toggle_panel(panel_id: String, context: Dictionary = {}) -> void:
    pass

func focus_panel(panel_id: String) -> void:
    pass

func set_context_panel(panel_id: String, context: Dictionary = {}) -> void:
    pass

func open_modal(modal_id: String, context: Dictionary = {}) -> void:
    pass

func push_toast(data: Dictionary) -> void:
    pass
```

## 6.6. PanelRegistry

Todo painel deve ser registrado.

Exemplo:

```gdscript
const PANELS: Dictionary = {
    "lot_info": {
        "title": "Lote",
        "type": "context",
        "dock": "left",
        "scene": "res://scenes/ui/LotInfoPanel.tscn"
    },
    "bills": {
        "title": "Contas",
        "type": "system",
        "dock": "left",
        "scene": "res://scenes/ui/BillsPanel.tscn"
    },
    "gazeta": {
        "title": "Gazeta",
        "type": "system",
        "dock": "right",
        "scene": "res://scenes/ui/GazetaPanel.tscn"
    }
}
```

## 6.7. Tipos de painel

| Tipo | Exemplo | Regra |
|---|---|---|
| HUD | topbar, statusbar | fixo, não fecha |
| Contextual | lote, imóvel, NPC selecionado | muda conforme seleção |
| Sistema | contas, extrato, carteira, leilões | abre por dock/aba |
| Modal | confirmação de compra, pagar conta | bloqueia até decisão |
| Toast | alerta rápido | temporário |
| Gazeta | jornal/eventos | histórico persistente |

## 6.8. ViewModels / Presenters

Painéis não devem misturar regra, formatação e visual.

Fluxo correto:

```text
GameState fornece dados crus
→ ViewModel transforma em dados prontos para tela
→ View renderiza
→ View emite intenção do jogador
→ GameState executa ação
→ EventBus atualiza a UI
```

Exemplo:

```gdscript
extends RefCounted
class_name LotPanelViewModel

static func build(lot: Dictionary, player: Dictionary, auctions: Dictionary) -> Dictionary:
    return {
        "title": "Lote %s" % str(lot.get("id", "")),
        "price_text": _format_currency(float(lot.get("price", 0.0))),
        "can_bid": true,
        "status_text": str(lot.get("status", ""))
    }

static func _format_currency(value: float) -> String:
    return "R$ %.2f" % value
```

## 6.9. Regras de UI

- O mapa deve permanecer visível sempre que possível.
- Painéis devem ficar nos docks laterais.
- Modais são usados apenas para decisões críticas.
- Toasts são usados para eventos rápidos.
- Gazeta guarda eventos importantes.
- Statusbar mostra estado persistente.
- MainHUD não deve acumular todos os botões do jogo.
- Nenhum painel deve usar `visible = true` solto fora do UIManager.

---

# 7. Identidade Visual da UI

## 7.1. Estética

A UI do IP deve ser:

```text
Institucional
Elegante
Sóbria
Imperial
Legível
Financeira
Estratégica
```

## 7.2. Paleta oficial

| Nome | Hex | Uso |
|---|---|---|
| Ink | `#0D0D0F` | fundo principal |
| Ink Mid | `#16161A` | painéis escuros |
| Ink Soft | `#1E1E24` | áreas internas |
| Gold | `#C9A84C` | acento, títulos, bordas ativas |
| Gold Light | `#E8C97A` | destaques fortes |
| Gold Dim | `#7A622A` | detalhes discretos |
| Parchment | `#F2E8D0` | texto principal claro |
| Parchment Dim | `#C4B896` | texto secundário |
| Red | `#C94C4C` | alerta, atraso, erro |
| Green | `#4CA87A` | sucesso, lucro, pago |
| Blue | `#4C7AC9` | informação, reputação, institucional |

## 7.2.1. Paleta oficial do mapa

A UI do IP usa `Ink + Gold + Parchment`. O mapa não deve repetir a mesma massa escura da interface: ele precisa parecer cidade viva, com leitura territorial clara.

Fonte de código: `scripts/map/map_visual_palette.gd`.

| Função | Hex | Uso |
|---|---|---|
| Verde urbano | `#263F2B` | base territorial, áreas verdes |
| Verde premium | `#385F3B` | áreas arborizadas/valorizadas |
| Terra/lote vazio | `#705738` | terreno e lotes sem construção |
| Areia/praia | `#BDA868` | litoral e classe intermediária |
| Água | `#245973` | mar, rio, guia costeiro |
| Asfalto | `#15171C` | ruas locais |
| Calçada | `#B0ADA0` | calçadas, ponte/acesso claro |
| Prédio comum | `#5C606E` | construções genéricas |
| Prédio comercial | `#48596B` | construção comercial/financeira |
| Prédio institucional | `#7A622A` | construção institucional |
| Disponível | `#616360` | lote jogável livre |
| Bloqueado | `#333339` | lote/bairro não liberado |
| Selecionado/premium | `#E8C97A` | seleção, destaque nobre |
| Jogador | `#2F6FED` | propriedade do jogador |
| Leilão | `#D99032` | lote em disputa |
| Obra | `#D6B13F` | construção em andamento |
| Concluído/lucro | `#4CA87A` | ativo funcional, lucro, regular |
| Degradado | `#6B5A46` | abandono/degradação |
| Interditado | `#C94C4C` | risco, bloqueio, penalidade |

Regra: ouro é acento de seleção/oportunidade, não preenchimento dominante. A variação cromática maior pertence ao mapa, estados territoriais, NPCs e eventos visuais.

## 7.3. Tipografia

| Uso | Fonte |
|---|---|
| Logotipo e títulos | Cinzel |
| Corpo de texto | Crimson Pro |
| Valores, moeda, números | JetBrains Mono |

Observação: se as fontes não estiverem disponíveis no runtime Godot, usar fontes locais equivalentes ou embutidas no projeto. Não depender de carregamento web.

## 7.4. Regras visuais

- Painéis escuros com borda dourada de baixa opacidade.
- Padding interno mínimo de `14px`.
- Cores de alerta devem ser consistentes.
- Valores financeiros devem usar fonte monoespaçada.
- Botões críticos devem usar modal de confirmação.
- A interface deve evitar excesso de informação simultânea.

---

# 8. Módulo 22B — Mundo Visual, Ambientação e Fluxo Urbano

## 8.1. Responsabilidade

O **Módulo 22B** controla toda representação visual do mundo dentro do mapa:

- bairros;
- lotes;
- terrenos;
- imóveis;
- negócios;
- construções;
- estados visuais;
- pessoas;
- veículos;
- ruas;
- calçadas;
- placas;
- sinalização;
- céu;
- iluminação;
- clima visual;
- mato, terra, areia, asfalto e calçamento;
- guardas, fiscais e funcionários fardados;
- eventos visuais urbanos.

Referências visuais oficiais do mapa:

- `333.png` na raiz do projeto: referência principal do mapa jogável, com cidade litorânea, bairros nomeados, ruas/avenidas, zonas por vocação, costa, rio, porto, centro urbano e ativos estratégicos.
- `111.png` na raiz do projeto: referência de macrovisão/expansão, com cidade em partes, legenda lateral, infraestrutura ampla e continuidade territorial.

O 22B deve usar essas imagens como guia de composição, ambientação e acabamento. Ele não cria regra de UPT, leilão, desbloqueio, renda ou população; recebe o estado dos módulos de domínio e transforma em leitura visual.

## 8.2. Regra central

```text
O Mundo Visual não calcula regra econômica, populacional, fiscal, patrimonial ou de leilão.
Ele recebe dados dos módulos de domínio e transforma esses dados em aparência, movimento, densidade e feedback visual.
```

## 8.3. Estrutura recomendada

```text
scripts/world/
├── world_view_manager.gd
├── world_visual_resolver.gd
├── neighborhood_visual_controller.gd
├── lot_visual_controller.gd
├── building_visual_resolver.gd
├── visual_state_resolver.gd
├── world_overlay_manager.gd
├── population/
│   ├── visual_population_manager.gd
│   ├── pedestrian_spawner.gd
│   ├── pedestrian_agent.gd
│   ├── pedestrian_route_resolver.gd
│   └── crowd_density_resolver.gd
├── vehicles/
│   ├── vehicle_visual_manager.gd
│   ├── vehicle_spawner.gd
│   └── vehicle_route_resolver.gd
└── events/
    ├── world_event_visualizer.gd
    ├── public_order_event_visualizer.gd
    ├── utility_maintenance_visualizer.gd
    └── tourism_event_visualizer.gd
```

Dados:

```text
data/visual/
├── building_visuals.csv
├── neighborhood_visual_profiles.csv
├── person_archetypes.csv
├── person_outfits.csv
├── person_appearance_variants.csv
├── vehicle_visual_types.csv
├── road_visual_types.csv
├── signage_visuals.csv
└── environment_visual_rules.csv
```

## 8.4. Construções visuais

A aparência de uma construção deve ser resolvida por:

```text
tipo econômico
+ nível
+ porte
+ vocação do bairro
+ classe de localização
+ estado visual
+ maturidade
+ degradação
+ evento atual
= variante visual final
```

Exemplo:

```text
hotel + nível 3 + praia + ativo = hotel_beach_level_3
hotel + nível 3 + centro urbano + ativo = hotel_urban_level_3
hotel + nível 3 + degradado = hotel_degraded_level_3
```

## 8.5. Estados visuais obrigatórios

| Estado | Visual esperado |
|---|---|
| terreno vazio | lote limpo ou mato simples |
| obra em andamento | cones, andaime, operários, material |
| ativo concluído | prédio funcional |
| premium/reformado | fachada limpa, jardim, brilho, detalhes |
| degradado | sujeira, rachaduras, mato, cor apagada |
| interditado | faixa, placa, fiscal/guarda |
| em leilão | placa de leilão, destaque visual |
| recuperação | operários, reforma, limpeza |

---

# 9. Pessoas Visuais

## 9.1. Regra central

```text
Pessoas visuais são representações agregadas do fluxo urbano.
Elas não são participantes econômicos individuais.
```

O sistema deve usar combinação de:

```text
arquétipo
+ roupa compatível
+ corpo/base
+ tom de pele
+ cabelo/acessório
+ comportamento
+ contexto de spawn
```

## 9.2. Escopo MVP

Para o MVP, usar 5 a 10 arquétipos.

Exemplo:

```text
morador comum
trabalhador
cliente
turista
operário
guarda/fiscal
funcionário de utilidade
funcionário de comércio/hotel
rico/executivo
entregador/motorista
```

Escopo futuro:

```text
até 50 arquétipos
até 50 roupas/variações
variações de etnia, corpo, cabelo, acessórios e animações
```

## 9.3. Diversidade visual

Funcionários de uma mesma empresa podem usar a mesma farda, mas devem variar características físicas.

Exemplo:

```text
Equipe de energia:
- técnico 1: uniforme azul, pele clara, capacete
- técnico 2: uniforme azul, pele negra, capacete
- técnico 3: uniforme azul, pele parda, sem capacete
```

## 9.4. Regra de contexto

Cada arquétipo deve ter:

- contexto permitido;
- ativos compatíveis;
- zonas de spawn;
- raio de atuação;
- comportamento padrão;
- exceções por evento.

### Tipos vinculados a estabelecimento

Exemplos:

```text
garçom
funcionário de hotel
caixa
atendente de banco
vendedor
porteiro
frentista
segurança privada
```

Regra:

```text
Só aparecem quando houver ativo compatível ativo.
Devem ficar dentro, na entrada, na frente ou no entorno imediato do ativo.
```

Exemplo:

```text
Garçom:
- ativos compatíveis: restaurante, hotel, resort, bar, quiosque
- zona: dentro, entrada, frente ou calçada próxima
- raio: local
```

### Tipos móveis ou urbanos

Exemplos:

```text
técnico de utilidade
guarda
policial
bombeiro
fiscal
entregador
limpeza urbana
motorista
```

Regra:

```text
Podem operar em vários bairros, mas sua presença deve ser influenciada por eventos, infraestrutura, demanda, manutenção, fiscalização ou atividade regional.
```

## 9.5. Zonas de atuação

```text
inside_building
front_of_building
lot_area
sidewalk
street
district_route
city_route
event_area
restricted_area
beach_area
```

## 9.6. Catálogo de pessoas

Exemplo `person_archetypes.csv`:

```csv
id,label,category,allowed_outfits,default_behavior,spawn_context,roaming_scope
resident_common,Morador comum,civil,casual_simple|casual_medium,walk,residential,district
tourist_beach,Turista de praia,tourist,beachwear|casual_light,walk_photo,beach,district
waiter,Garçom,worker,uniform_restaurant,serve,restaurant|hotel,local
utility_energy_worker,Técnico de energia,worker,uniform_energy,work,utility|any_building,city
police_guard,Guarda imperial,security,uniform_guard,patrol,governance|event|street,district
```

---

# 10. Veículos Visuais

## 10.1. Tipos previstos

MVP:

```text
carro comum
carro premium
veículo de utilidade
caminhão de obra
veículo de guarda/fiscalização
van turística
entregador/moto ou bicicleta
```

Futuro:

```text
ônibus
caminhão de lixo
caminhão logístico
ambulância
bombeiro
carro oficial do Império
transporte particular urbano
veículo de concessionária
```

## 10.2. Contexto

| Região/Eventos | Veículos esperados |
|---|---|
| bairro simples | carros comuns, ônibus |
| bairro premium | carros melhores |
| comércio | entregas, clientes |
| logística | caminhões |
| praia/turismo | vans turísticas |
| obra | caminhão de obra |
| governança | viaturas, carros oficiais |
| manutenção | veículos de utilidade |

## 10.3. Marcas reais

Evitar marcas reais sem licença.

Usar nomes genéricos ou fictícios:

```text
Transporte por aplicativo
Transporte particular urbano
Mobilidade IP
ChamaCar
TransImperial
VaiJá Mobilidade
```

---

# 11. Eventos Visuais Urbanos

## 11.1. Responsabilidade

Eventos visuais urbanos dão vida à cidade.

Podem ser:

- apenas ambientais;
- informativos;
- conectados a eventos reais do jogo;
- conectados à Gazeta;
- conectados a notificações.

## 11.2. Exemplos

```text
blitz policial
fiscalização em imóvel
manutenção de energia
manutenção de água/saneamento
cliente entrando em comércio
turista chegando ao hotel
transporte pegando passageiro
operários em obra
limpeza urbana
bombeiros em ocorrência
perturbação pública
entrega em comércio
protesto leve
evento turístico
```

## 11.3. Regra de coerência

```text
Nenhum evento visual deve aparecer em contexto incoerente sem regra explícita.
```

Exemplos:

- garçom não deve andar aleatoriamente em zona industrial;
- técnico de energia pode aparecer em qualquer bairro se houver manutenção;
- guarda pode aparecer em blitz, governança, evento crítico ou área restrita;
- turista aparece preferencialmente em hotel, praia, porto, aeroporto e áreas turísticas.

## 11.4. Evento de ordem pública

Evitar nomes grosseiros no sistema final.

Em vez de:

```text
npc_bebum
```

Usar:

```text
public_order_disturbance
citizen_altered
ocorrência de ordem pública
```

Visualmente, pode haver personagem cambaleando ou andando de forma engraçada, mas a documentação deve manter linguagem limpa e coerente.

---

# 12. Estradas, Solo, Placas e Ambiente

## 12.1. Tipos de solo e terreno

```text
terra
grama
areia
mato
dunas
praia
calçamento
asfalto
paralelepípedo
canteiro
praça
área degradada
área premium arborizada
```

## 12.2. Vias e infraestrutura urbana

```text
rua simples
avenida
estrada de terra
rua asfaltada
calçada
faixa de pedestre
rotatória
ponte
ferrovia
trilho
porto
aeroporto
ciclovia
poste
semáforo
```

## 12.3. Sinalização e mobiliário urbano

```text
placa de rua
placa de leilão
placa de vende-se
placa de obra
placa de interditado
placa de hotel
placa de banco
semáforo
poste
banco de praça
lixeira
ponto de ônibus
quiosque
totem turístico
```

## 12.4. Céu, clima e iluminação

MVP:

```text
dia claro fixo
céu estilizado
iluminação limpa
```

Futuro:

```text
dia/noite
chuva
nuvens
pôr do sol
iluminação urbana
alta temporada mais viva
eventos com decoração
```

---

# 13. Performance Visual

## 13.1. Regras obrigatórias

```text
Não simular população real 1:1.
Não instanciar veículos infinitos.
Usar amostragem visual.
Usar pooling.
Usar LOD.
Reduzir animações longe da câmera.
Atualizar densidade em intervalos, não todo frame.
Preferir placeholders simples no MVP.
```

## 13.2. Limites iniciais sugeridos

MVP:

```text
5 a 10 arquétipos de pessoas
20 a 80 pessoas visuais simultâneas
5 a 10 tipos de veículos
10 a 40 veículos simultâneos
prédios low poly
animações simples
```

Futuro:

```text
até 50 arquétipos de pessoas
até 50 roupas/variações
100 a 300 pessoas visuais, se performance permitir
veículos por perfil regional
LOD por distância da câmera
```

---

# 14. Testes e Validação

## 14.1. Testes obrigatórios

- GUT para módulos `RefCounted`.
- Pytest para simulações de balanceamento.
- Godot headless deve inicializar sem erro.
- Testes de UI devem validar abertura/fechamento/foco de painéis.
- Testes visuais devem ao menos validar que resolvers retornam dados consistentes.

## 14.2. Comandos

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial \
  --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

```bash
.venv/bin/python -m pytest -q
```

## 14.3. Testes do UIManager

Devem cobrir:

- abrir painel no dock correto;
- fechar painel;
- alternar aba;
- impedir sobreposição indevida;
- abrir modal;
- fechar modal;
- atualizar topbar via evento;
- atualizar statusbar via evento;
- exibir toast via evento.

---

# 15. Roadmap Recomendado de Implementação

## 15.1. Próximo passo imediato

```text
Fase 22A.1 — UIManager e layout fixo
```

Entregas:

- `UIManager`;
- `TopBar`;
- `LeftDock`;
- `RightDock`;
- `BottomStatusBar`;
- `ToastLayer`;
- `ModalLayer`;
- `PanelRegistry`;
- migração inicial dos painéis atuais.

## 15.2. Depois

```text
Fase 22A.2 — ViewModels dos painéis principais
Fase 22A.3 — Gazeta visual organizada
Fase 22A.4 — testes de UI
Fase 22B.1 — cidade visual mínima
Fase 22B.2 — construções e estados visuais
Fase 22B.3 — população visual MVP com 5 a 10 arquétipos
Fase 22B.4 — veículos e eventos urbanos simples
```

---

# 16. Regras Oficiais Consolidadas

## 16.1. Regra de UI

```text
A UI do IP é um sistema próprio.
Todo painel deve ser registrado no UIManager.
Painéis não podem abrir, fechar, focar ou reposicionar outros painéis diretamente.
MainHUD não deve acumular botões de todos os sistemas.
Views apenas renderizam dados e emitem intenções do jogador.
ViewModels transformam dados do GameState em dados prontos para apresentação.
GameState não conhece layout, abas, janelas ou componentes visuais.
```

## 16.2. Regra do Mundo Visual

```text
O Mundo Visual é responsável pela apresentação gráfica do mapa, bairros, lotes,
imóveis, negócios, pessoas, veículos, estradas, sinalização, natureza, céu,
iluminação, clima, guardas, funcionários e fluxo urbano.

Ele não calcula regras econômicas, populacionais, fiscais ou patrimoniais.
Ele traduz dados dos módulos de domínio em aparência, movimento, densidade,
variação visual e feedback para o jogador.
```

## 16.3. Regra de pessoas visuais

```text
Pessoas visuais são amostras agregadas da população simulada.
Cada pessoa visual é formada por arquétipo, roupa compatível, aparência física,
tom de pele, acessório, comportamento e contexto de spawn.

Funcionários de uma mesma empresa podem compartilhar uniforme, mas devem variar
características físicas para evitar clones.
```

## 16.4. Regra de contexto visual

```text
Arquétipos vinculados a estabelecimentos só aparecem em ativos compatíveis.
Arquétipos urbanos ou móveis podem circular por mais regiões, mas precisam de
contexto coerente, evento, infraestrutura, demanda ou regra explícita.
```

## 16.5. Regra de marcas reais

```text
Evitar marcas reais no jogo final sem licença.
Usar nomes genéricos ou marcas fictícias do universo IP.
```

---

# 17. Validação Prática de Conformidade

## 17.1. Verificação de tipagem e parse

O projeto tem `warnings_as_errors = true` no GDScript. Para verificar se todo o código está em conformidade:

```bash
# Verificar se o projeto inteiro carrega sem erros
cd 02_godot_project/ip---imperio-patrimonial
godot --headless --path . --quit --verbose 2>&1 | grep -i "parse error\|script error\|warning.*treated as error"
```

**Esperado:** nenhuma saída (sucesso).

## 17.2. Varredura de tipagem — anti-padrão `var x := dict.get(...)`

```bash
# Buscar atribuições que inferem Variant de Dictionary.get()
grep -rn 'var \w\+ := \w\+\.get(' scripts/ autoload/ tests/ --include="*.gd" \
  | grep -v 'var \w\+ := str(' \
  | grep -v 'var \w\+ := float(' \
  | grep -v 'var \w\+ := int(' \
  | grep -v 'var \w\+ := bool(' \
  | grep -v 'var \w\+ := Vector2(' \
  | grep -v 'var \w\+ := Vector3('
```

**Esperado:** nenhuma ocorrência.

## 17.3. Execução completa da suíte GUT

```bash
cd 02_godot_project/ip---imperio-patrimonial
godot --headless --script addons/gut/gut_cmdln.gd \
  -gdir=res://tests -ginclude_subdirs -gexit
```

**Esperado:** todas as suítes passando.

## 17.4. Testes Python (balanceamento)

```bash
cd 02_godot_project/ip---imperio-patrimonial
.venv/bin/python -m pytest -q
```

**Esperado:** todos passando.

## 17.5. Checklist de conformidade

| Item | Comando | Critério |
|---|---|---|
| Tipagem rígida | varredura `dict.get()` | 0 ocorrências |
| Parse do projeto | `godot --path . --quit --verbose` | 0 erros/avisos |
| Testes GUT | `gut_cmdln.gd -gdir=res://tests -gexit` | 100% passando |
| Testes Python | `pytest -q` | 100% passando |
| Inicialização headless | `godot --headless --path . --quit` | sem crashes |

## 17.6. Erro comum e solução

**Sintoma:** `SCRIPT ERROR: Parse Error: The variable type is being inferred from a Variant value`  
**Causa:** `var x := dict.get("key", default)` onde `get()` retorna `Variant`  
**Solução:**

```gdscript
# ❌ Incorreto
var amount := data.get("amount", 0.0)

# ✅ Correção 1 — tipagem explícita + conversão
var amount: float = float(data.get("amount", 0.0))

# ✅ Correção 2 — inferência via função tipada
var amount := float(data.get("amount", 0.0))
```

---

# 18. Frase-guia do Desenvolvimento Visual

```text
Primeiro fazer o IP funcionar bem.
Depois fazer o IP ser entendido visualmente.
Depois fazer o IP encantar.
```

---

# 19. Decisão Final

A próxima prioridade oficial recomendada é:

```text
Módulo 22A — Interface Gráfica / UIManager
```

Motivo:

```text
Os sistemas do IP já cresceram o suficiente para exigir uma interface organizada,
com painéis previsíveis, eventos claros, notificações corretas e mapa sempre visível.
Sem isso, cada novo módulo aumenta o caos visual.
```

Após estabilizar o 22A, iniciar:

```text
Módulo 22B — Mundo Visual, Ambientação e Fluxo Urbano
```

com escopo inicial reduzido:

```text
mapa visual mínimo
construções mais identificáveis
estados visuais claros
5 a 10 arquétipos de pessoas
poucos veículos simples
eventos urbanos leves
```
