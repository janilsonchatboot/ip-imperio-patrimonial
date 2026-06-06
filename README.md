# IP - Imperio Patrimonial

**Simulador patrimonial, urbano, financeiro e institucional em desenvolvimento.**

IP - Imperio Patrimonial e um jogo independente brasileiro de estrategia economica, construido em Godot, onde o jogador compra terrenos, construi ativos, disputa leiloes, acompanha indicadores, gerencia contas, investe em papeis e compete com NPCs dentro de uma cidade em expansao.

O projeto ainda esta em fase de prototipo/MVP evolutivo. A base jogavel ja existe, mas regras, balanceamento, arte visual, interface e sistemas economicos continuam em desenvolvimento ativo.

## Visao Geral

A proposta do IP e transformar a gestao patrimonial em jogo: cada decisao afeta caixa, reputacao, oportunidades, restricoes, renda mensal, leiloes, crescimento urbano e disputa com outros participantes.

O jogador atua em uma cidade ficticia inspirada em dinamicas urbanas brasileiras, com bairros, vocacoes regionais, terrenos, construcoes, concessoes, servicos, governo, mercado financeiro, Gazeta Patrimonial e concorrentes controlados por IA.

## O Que Torna o Projeto Diferente

- **Patrimonio como jogo central:** terrenos, imoveis, negocios, concessoes e investimentos nao sao apenas numeros; eles aparecem no mapa e entram no ciclo economico.
- **Cidade em expansao gradual:** o mapa usa uma grade visual 50x40 com UPT v0.3, bairros desbloqueados progressivamente e leitura territorial por setores.
- **Disputa economica real:** leiloes publicos, privados, concessoes, venda de ativos e decisoes de NPCs formam um mercado em movimento.
- **NPCs com estrategia:** participantes competidores compram, constroem, disputam oportunidades e evoluem conforme nivel, caixa e perfil.
- **UI de cockpit patrimonial:** dashboard, docks laterais, paineis contextuais e popups de gestao separam resumo, analise e decisao.
- **Governanca e reputacao:** atraso de contas, restricoes, multas, regularidade e relacionamento institucional afetam o jogo.

## Estado Atual

O prototipo atual ja possui:

- projeto Godot funcional;
- mapa 3D procedural com grade visual 50x40, bairros, quadras, ruas, calçadas, lotes, marcos civicos e camadas de leitura territorial;
- sistema de lotes com bairro, classe, vocacao, zona, preco, UPT, status visual, dono e construcao;
- compra direta MVP, leiloes de lote, leiloes privados, concessoes MVP e popup central de detalhes;
- construcoes com tempo de obra, progresso visual, UPT, ocupacao de um ou mais lotes e renda mensal;
- dashboard patrimonial com caixa, patrimonio, receita, custos, resultado mensal, contas, reputacao, NPCs e cidade;
- Central de Gestao com janelas para contas, leiloes, banco, carteira, empreendimentos, equipe, governo, regiao e NPCs;
- Gestao de Contas com pagamento individual, pagamento total, selecao automatica e prioridade por contas antigas/menores;
- Bolsa Imperial com compra, venda e leitura de papeis;
- Gazeta Patrimonial com eventos do jogo;
- governanca, restricoes, reputacao e informacoes institucionais;
- NPCs iniciais competindo com o jogador e evolucao progressiva planejada;
- suite automatizada de testes Godot/GUT e Python.

Consulte o estado detalhado em [docs/status_modulos_implementacao.md](docs/status_modulos_implementacao.md) e a validacao em [README_TESTS.md](02_godot_project/ip---imperio-patrimonial/README_TESTS.md).
<img width="1672" height="941" alt="333" src="https://github.com/user-attachments/assets/3f7d90cd-f4c5-4257-8b49-219cbfb6ae15" />

## Para Jogadores

No estado atual, o jogo permite experimentar o ciclo principal:

1. observar o bairro inicial;
2. comprar ou disputar terrenos;
3. construir ativos;
4. acompanhar renda, custos e contas;
5. pagar dividas manual ou automaticamente;
6. disputar leiloes;
7. acompanhar NPCs e noticias;
8. usar paineis de gestao para tomar decisoes.

O visual ainda e procedural e funcional. A direcao artistica final, assets definitivos, animacoes, polimento de cidade e sistemas de fim de jogo serao refinados em fases posteriores.

## Apoio ao Projeto

IP - Imperio Patrimonial e um projeto independente em desenvolvimento. Futuras demos, builds jogaveis, versoes de apoiadores ou canais oficiais de apoio poderao ser publicados pelo autor em etapas posteriores.

Enquanto isso, este repositório funciona como base tecnica e documental do projeto.

## Roteiro Publico

Prioridades atuais:

- consolidar o bairro inicial como primeira experiencia jogavel completa;
- amadurecer mercado de leiloes, venda de imoveis e concessoes;
- melhorar a Bolsa Imperial e os investimentos;
- aprofundar a tomada de decisao dos NPCs;
- refinar a navegacao e leitura do mapa;
- fortalecer governanca, restricoes, auditorias e relatorios;
- estabilizar performance, testes e arquitetura modular.

Os modulos 23 e 24, relacionados a finais/vitoria/game over e multiplayer futuro, ficam reservados para uma fase posterior, quando a jogabilidade principal estiver mais madura.

## Para Desenvolvedores e IAs

Antes de alterar o projeto, leia:

- [01_documentacao/CONTEXTO_PARA_IA.md](01_documentacao/CONTEXTO_PARA_IA.md)
- [PAINEL_IP.md](PAINEL_IP.md)
- [11_modulos/ORDEM_DE_IMPLEMENTACAO.md](11_modulos/ORDEM_DE_IMPLEMENTACAO.md)
- [docs/modulos/_index.md](docs/modulos/_index.md)
- [docs/submodulos/_index.md](docs/submodulos/_index.md)
- [docs/regras/_index.md](docs/regras/_index.md)
- [02_godot_project/ip---imperio-patrimonial/README_TESTS.md](02_godot_project/ip---imperio-patrimonial/README_TESTS.md)

Regras tecnicas importantes:

- `GameState` deve permanecer como orquestrador fino.
- `MapGenerator` deve permanecer como coordenador visual.
- Logica de dominio deve ficar em processadores, builders ou submodulos especificos.
- `PAINEL_IP.md` e `11_modulos/ORDEM_DE_IMPLEMENTACAO.md` sao guias oficiais de navegacao e implementacao.
- Contagem e comandos de validacao devem ser centralizados em `README_TESTS.md`.
- Arquivos de desenvolvimento local, `.env`, PDFs, artefatos e mockups soltos nao devem ser versionados sem necessidade real.

## Estrutura do Repositorio

```text
.
├── 01_documentacao/                 # Documentacao mestre, contexto IA e historico
├── 02_godot_project/                # Projeto Godot principal
│   └── ip---imperio-patrimonial/
│       ├── autoload/                # Autoloads do jogo
│       ├── data/                    # Dados usados pelo Godot
│       ├── scenes/                  # Cenas Godot
│       ├── scripts/                 # Codigo GDScript
│       └── tests/                   # Testes GUT
├── data/                            # Dados estruturados externos e balanceamento
├── docs/                            # Modulos, submodulos, regras e status
├── spec/                            # Contratos e especificacoes estruturais
├── tests/                           # Testes Python de balanceamento
├── 11_modulos/                      # Taxonomia e ordem oficial de implementacao
├── PAINEL_IP.md                     # Painel principal de orientacao do projeto
├── README.md                        # Vitrine publica do projeto
└── LICENSE                          # Licenca vigente
```

## Modulos Oficiais

O projeto e organizado em 24 modulos oficiais. Os principais em desenvolvimento ativo incluem:

- [Módulo 1 - Nucleo do Jogo](docs/modulos/nucleo.md)
- [Módulo 2 - Participantes, Jogador e Progressao](docs/modulos/participantes.md)
- [Módulo 3 - Mapa, Regioes e UPT](docs/modulos/mapa.md)
- [Módulo 4 - Terrenos, Imoveis e Construcoes](docs/modulos/terrenos.md)
- [Módulo 11 - Bancos, Credito e Financiamentos](docs/modulos/bancos_credito.md)
- [Módulo 12 - Investimentos, Papeis e Dividendos](docs/modulos/investimentos.md)
- [Módulo 13 - Leiloes Publicos, Privados e Mercado Secundario](docs/modulos/leiloes.md)
- [Módulo 14 - NPCs, Personalidades e Estrategias](docs/modulos/npcs.md)
- [Módulo 15 - Sistema de Governanca Patrimonial](docs/modulos/governanca.md)
- [Módulo 20 - Jornal / Gazeta Patrimonial](docs/modulos/gazeta.md)
- [Módulo 22 - Interface, Graficos e Manual do Jogador](docs/modulos/interface.md)

A lista completa fica em [11_modulos/MODULOS_OFICIAIS_IP.md](11_modulos/MODULOS_OFICIAIS_IP.md).

## Como Executar

O projeto principal fica em:

```text
02_godot_project/ip---imperio-patrimonial
```

Abra essa pasta no Godot 4.6 ou execute os testes pelo terminal.

## Testes

Godot/GUT:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

Python:

```bash
.venv/bin/python -m pytest -q
```

Os comandos, escopo e estado atual da suite ficam centralizados em:

- [02_godot_project/ip---imperio-patrimonial/README_TESTS.md](02_godot_project/ip---imperio-patrimonial/README_TESTS.md)

## Licenca e Uso

Este projeto **nao esta sob licenca MIT**.

A licenca vigente esta publicada em [LICENSE](LICENSE): todos os direitos sao reservados ao autor. O acesso ao repositorio nao concede permissao automatica para copiar, modificar, redistribuir, vender, sublicenciar, publicar ou reutilizar codigo, documentacao, assets, nome, marca, textos, personagens, lore, identidade visual ou materiais relacionados ao IP - Imperio Patrimonial.

Builds jogaveis, demos ou versoes de apoiadores poderao ter termos proprios definidos pelo autor.

## Aviso de Desenvolvimento

Este README e uma vitrine publica e um ponto de entrada. Ele nao substitui a documentacao tecnica interna, os modulos oficiais, os submodulos, as regras e o `CONTEXTO_PARA_IA.md`.

O projeto muda com frequencia. Para trabalho tecnico, sempre confirme o estado atual nos arquivos do repositorio e nos testes antes de assumir que uma regra antiga ainda esta vigente.

---

**IP - Imperio Patrimonial**

Construa. Valorize. Domine.
