# Submódulo 3.1 — Regiões e Bairros Fictícios

## Responsabilidade

Registrar bairros e regiões do mapa, mantendo a identidade territorial do jogo.

O Documento Mestre define que o mapa deve ser inspirado em Natal/RN, mas com nomes fictícios e identidade própria. As regiões devem sustentar praias, áreas turísticas, zonas residenciais, zonas comerciais, polos logísticos, áreas institucionais e áreas de desenvolvimento futuro.

A imagem de referência gerada para o projeto passa a orientar a primeira versão do mapa base: **IP — Mapa Base da Cidade**, com 22 bairros fictícios, Rio Potengi, costa atlântica, pontes, avenidas principais, porto, áreas residenciais, turísticas, mistas, logísticas e institucionais.

As referências visuais de mapa em partes representam a cidade completa e sua expansão de longo prazo. Na regra do jogo, porém, a expansão territorial acontece **bairro por bairro**: cada bairro/região possui estado próprio de bloqueio, prévia, liberação parcial e maturação econômica.

## Implementação atual

Parcial.

Há dados em:

- `data/balance/neighborhoods.csv`
- `data/balance/json/neighborhoods.json`

Campos atuais da tabela:

- `id`
- `name`
- `inspiration`
- `location_class`
- `price_m2`
- `vocation`
- `zone`
- `market_demand`
- `tourism_factor`

O código já usa esses bairros para gerar os dados territoriais dos lotes da grade visual 50x40. No protótipo visual, os bairros são distribuídos em blocos contíguos na ordem de acesso, começando pelo bairro mais barato (`Nova Esperança`), mas a quantidade de células por bairro é ponderada por `playable_lots` da régua UPT v0.3. Assim, bairros comuns ficam na faixa de 70 a 100 lotes, Centro Imperial e bairros premium ocupam áreas maiores, e o mapa deixa de representar um bairro inteiro com poucos quadrados iguais. Os lotes já recebem bairro, classe, vocação, zona, demanda, fator turístico, tipo de lote e preço regional.

A disponibilidade de aquisição deve continuar ligada ao estado do bairro e dos lotes. Mesmo quando um bairro for desbloqueado, a liberação operacional deve ocorrer por fatias de aproximadamente `25%` da área/UPT do bairro, começando pelos lotes piores e mais baratos, mantendo leilões, reputação, interesse explícito e eventos como mecanismos de progressão.

## Bairros oficiais

A lista atual de 22 bairros segue a imagem de referência:

| # | Bairro | Vocação base |
|---:|---|---|
| 1 | Porto Azul | Logística portuária |
| 2 | Nova Redinha | Residencial costeiro |
| 3 | Dunas do Sol | Turismo de dunas |
| 4 | Jardim Potengi | Residencial ribeirinho |
| 5 | Mar Serena | Turismo/hotelaria |
| 6 | Mirante Azul | Residencial valorizado |
| 7 | Vale Verde | Residencial popular |
| 8 | Rio Claro | Residencial/serviços |
| 9 | Lagoa Clara | Institucional/lazer |
| 10 | Alto do Farol | Residencial costeiro |
| 11 | Centro Imperial | Comercial central |
| 12 | Jardim das Palmeiras | Residencial planejado |
| 13 | Bela Enseada | Misto/turismo/serviços |
| 14 | Costa Clara | Turismo de praia |
| 15 | Praia Bela | Turismo premium |
| 16 | Vila Atlântica | Misto residencial/serviços |
| 17 | Morada do Vento | Residencial em expansão |
| 18 | Parque dos Coqueiros | Residencial inicial |
| 19 | Ponta Dourada | Turismo premium |
| 20 | Nova Esperança | Residencial inicial |
| 21 | Recanto das Pontes | Misto popular/logística |
| 22 | Distrito das Dunas | Turismo de dunas |

## Campos planejados para Region

Pelo Documento Mestre, uma região deve evoluir para conter:

- `id`;
- `nome`;
- `UPT_total`;
- `UPT_ocupada`;
- `populacao`;
- `capacidade_residencial`;
- `vocacao_atual`;
- `classe_turistica`;
- `classe_comercial`;
- `classe_logistica`;
- `infraestrutura`;
- `reputacao_regional`;
- `fluxo`;
- `demanda_comercial`;
- `demanda_turistica`;
- `valorizacao`.

## Integrações

- Mapa visual.
- Terrenos.
- Vocação regional.
- Demanda.
- Preço por classe.

## Pendências

- Definir recorte visual dos 22 bairros no mapa 3D.
- Criar estrutura `Region` em dados/código.
- Registrar estado de liberação por bairro/região.
- Calcular UPT, população, demanda, fluxo e valorização por região.
- Persistir estado regional.

## Critério de conclusão

O submódulo estará completo quando todo lote pertencer a uma região/bairro identificável.
