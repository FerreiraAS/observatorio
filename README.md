# Observatório

O [Observatório](https://ferreiraas.github.io/observatorio/) é um modelo em R Markdown para reunir e publicar dados de **Programas de Pós-Graduação (PPGs)** brasileiros. Permite acompanhar a formação de pesquisadores, consultar a produção bibliográfica e técnica e examinar indicadores de impacto, Objetivos de Desenvolvimento Sustentável (ODS) e relatórios de autoavaliação.

[Consultar o modelo publicado](https://ferreiraas.github.io/observatorio/) · [Ver exemplo (Observatório CR)](https://ppgcr-unisuam.github.io/observatoriocr/)

<a href="https://zenodo.org/badge/latestdoi/580590445"><img src="https://zenodo.org/badge/580590445.svg" alt="DOI"/></a>

<div style="text-align: center; font-size:14px">

Copyright © 2021-2026 Arthur de Sá Ferreira, DSc. Todos os direitos reservados.

<img src="https://raw.githubusercontent.com/FortAwesome/Font-Awesome/6.x/svgs/solid/circle-exclamation.svg" width="15" height="15"> <strong>Observatório</strong> é um software gratuito e NÃO vem com ABSOLUTAMENTE NENHUMA GARANTIA.

</div>

## Sumário

- [Conteúdo do Observatório](#conteúdo-do-observatório)
- [Instalação](#instalação)
- [Fontes de dados](#fontes-de-dados)
  - [Plataforma Sucupira](#plataforma-sucupira)
  - [Programa](#programa)
  - [Métricas](#métricas)
  - [Impacto](#impacto)
  - [Currículo Lattes](#currículo-lattes)
  - [APIs](#apis)
- [Objetivos de Desenvolvimento Sustentável](#objetivos-de-desenvolvimento-sustentável)
- [Como gerar o site e os relatórios](#como-gerar-o-site-e-os-relatórios)
- [Publicação no GitHub Pages](#publicação-no-github-pages)
- [Atualizações](#atualizações)
- [Observatórios publicados](#observatórios-publicados)
- [FAQ](#faq)
- [Licença](#licença)

## Conteúdo do Observatório

| Para consultar | Arquivos de origem |
| --- | --- |
| Indicadores gerais e gráficos interativos | [index.Rmd](index.Rmd) |
| Programa, pessoas, teses e dissertações | [programa.Rmd](programa.Rmd), [pessoas.Rmd](pessoas.Rmd), [repositorio.Rmd](repositorio.Rmd) |
| Produção bibliográfica e técnica | [bibliografica.Rmd](bibliografica.Rmd), [tecnica.Rmd](tecnica.Rmd) |
| Destaques, impactos e ODS | [destaques.Rmd](destaques.Rmd), [impactos.Rmd](impactos.Rmd), [ods.Rmd](ods.Rmd) |
| Downloads e relatórios | [downloads.Rmd](downloads.Rmd), [autoavaliacao.Rmd](autoavaliacao.Rmd), [consolidado.Rmd](consolidado.Rmd) |

## Instalação

1. Abra [observatorio.Rproj](observatorio.Rproj) no [RStudio](https://posit.co/download/rstudio-desktop/) com [R](https://www.r-project.org/) e Pandoc disponíveis. Execute os comandos na raiz do projeto.
2. Para os relatórios em PDF, instale uma distribuição LaTeX com XeLaTeX. Para as capturas de páginas, disponibilize Chrome ou Chromium para o pacote `chromote`.
3. Em uma sessão nova do R, execute o comando abaixo. O [script de dependências](Scripts/all-required-packages.R) verifica e carrega os pacotes. Se algum estiver ausente, instale os pacotes indicados e repita a verificação.

```r
source("Scripts/all-required-packages.R")
```

**Uma cópia do repositório não contém os dados anuais da Sucupira nem o cache local.** Para reproduzir os indicadores, obtenha as exportações do programa e confira as planilhas de entrada antes de renderizar.

## Fontes de dados

### **Plataforma Sucupira**

Crie a pasta `Sucupira/` na raiz do projeto e uma subpasta para cada ano, como `Sucupira/2024/` e `Sucupira/2025/`. O [script de seleção dos anos](Scripts/years-sucupira.R) considera pastas com quatro dígitos que contenham um arquivo XLSX.

1.  Acesse a [Plataforma
    Sucupira](https://sucupira.capes.gov.br/sucupira/)
2.  Clique no ícone "ACESSO RESTRITO" e faça login
3.  Clique no ícone "Coordenador de PPG" para acessar o conteúdo
4.  No menu "Relatórios", clique no ícone "Conferência de Programa"

Para cada ano de atividade do Programa, repita os seguintes passos:

1. No item "Categoria", mantenha a opção padrão "-- SELECIONE --"

2. Selecione o ano que deseja exportar os dados

3. Clique em "Gerar excel único com os dados do programa"

4. Na nova aba aberta, aparecerá a mensagem "Por favor, aguarde enquanto o relatório está sendo gerado". Após a compilação dos dados, clique em "Clique aqui para realizar o download"

5. Feche a nova aba e retorne à página principal da Plataforma Sucupira

6. Abra o arquivo "conferencia_programa.xls" e salve em formato XLSX (ex.: "conferencia_programa.xlsx")

7. Mova o arquivo "conferencia_programa.xlsx" para a pasta do ano correspondente

Mantenha apenas uma exportação anual em cada pasta, por exemplo `Sucupira/2025/conferencia_programa.xlsx`. Guarde cópias de segurança fora da pasta de leitura e feche a planilha antes de renderizar para evitar arquivos temporários.

### **Programa**

O **Observatório** pode exibir informações complementares, não disponíveis na Plataforma Sucupira, desde que organizadas em planilhas XLSX.

| Informação | Exemplos de planilhas em `PPG/` |
| --- | --- |
| Identificação e estrutura | `Dados Cadastrais.xlsx`, `Coordenação.xlsx`, `Infraestrutura.xlsx` |
| Formação e pesquisa | `Discentes.xlsx`, `Bolsas.xlsx`, `Grupos de Pesquisa.xlsx` |
| Produção e parcerias | `Produção.xlsx`, `Cooperações.xlsx`, `Financiadores.xlsx` |
| Planejamento e avaliação | `Planejamento estratégico.xlsx`, `Autoavaliação PPG.xlsx`, `Avaliação CAPES.xlsx` |

Consulte os [modelos de planilhas do programa](_Modelos/PPG/). Para adaptar o Observatório a outro PPG, substitua os dados de exemplo pelos do programa, preservando nomes de arquivos, abas e colunas. Comece por [_programa.yml](_programa.yml) e `PPG/Dados Cadastrais.xlsx`, e confira a identidade visual em `PPG/Images/`.

### Métricas

Para análise das métricas, as seguintes fontes são utilizadas:

-   [**Altmetric**](https://www.altmetric.com)
-   [**Dimensions**](https://www.dimensions.ai)
-   [**PlumX**](https://plu.mx)
-   SJR da [**SCImago**](https://www.scimagojr.com)
-   CiteScore da [**Scopus**](https://www.scopus.com/sources)
-   Webqualis da [**CAPES**](https://sucupira.capes.gov.br/sucupira/public/consultas/coleta/veiculoPublicacaoQualis/listaConsultaGeralPeriodicos.jsf)

A etapa inicial lê a planilha de classificação de periódicos em [Metrics/Qualis/](Metrics/Qualis/). Mantenha nessa pasta a versão que será usada na análise.

### **Impacto**

O **Observatório** utiliza arquivos exportados pela [Sage Policy Profile](https://policyprofile.sagepub.com). Para gerar os
arquivos, siga as seguintes etapas:

1. Utilize o link público do cadastro de cada docente no Sage Policy Profile.
2. Faça o download do arquivo em formato CSV.
3. Renomeie o arquivo com o nome do docente.
4. Salve o arquivo na pasta `Impacto/Sage Policy Profiles/`.

Exemplo de caminho para um arquivo CSV do docente

`Impacto/Sage Policy Profiles/policy-impact-export-2024-01-07_DOCENTE_1.csv`

### **Currículo Lattes**

O **Observatório** utiliza arquivos XML exportados pela [Plataforma Lattes](https://lattes.cnpq.br). Para gerar os
arquivos, siga as seguintes etapas:

1. Faça login na Plataforma Lattes.
2. Exporte o currículo em formato XML.
3. Salve o arquivo na pasta *Lattes xml*.

Exemplo de caminho para um currículo

`Lattes xml/lattes_DOCENTE_1.xml`

### APIs

Para obter dados de métricas, são utilizadas as seguintes APIs:

-   [**ORCID API**](https://info.orcid.org/documentation/features/public-api/)
    Para acesso a dados de *Invited positions*, *Membership*, *Services*, *Reviewer board*

-   [**Scopus API**](https://dev.elsevier.com/sc_apis.html) Para acesso a dados da Scopus e SciVal

-   [**CrossRef API**](https://github.com/ropensci/rcrossref) Para acesso a dados da CrossRef

Configure somente as credenciais dos serviços utilizados. No R, abra `file.edit("~/.Renviron")`, preencha as variáveis necessárias, salve e reinicie a sessão. Mantenha as credenciais fora do repositório e dos arquivos publicados.

```text
ORCID_TOKEN="TOKEN"
crossref_email="EMAIL"
Elsevier_API="KEY"
```

## Objetivos de Desenvolvimento Sustentável

A [página ODS](ods.Rmd) apresenta uma tabela geral e uma tabela para cada um dos 17 objetivos. Clique em uma fatia da rosca ou em um item da legenda para consultar as produções daquele objetivo. As tabelas permitem pesquisar, copiar e exportar os resultados em CSV ou PDF.

### Como interpretar os gráficos

- **Cobertura da análise** indica quantas produções com DOI têm resumo disponível para análise.
- **Proporção com ODS identificado** considera as produções com pelo menos um ODS entre aquelas cujo resumo foi analisado. Cada DOI entra uma vez nesse cálculo.
- **Gráfico de rosca** mostra a distribuição das associações entre produções e ODS. Uma produção vinculada aos ODS 3 e 5 conta como uma produção e duas associações.
- **Gráfico de barras** mostra o número de produções por objetivo. A soma das barras corresponde ao total no centro da rosca.

### Como a classificação funciona

1. [resumos-ods.R](Scripts/resumos-ods.R) extrai os DOIs da aba `Produções - Detalhes`, reúne os registros por DOI e busca os resumos no [Europe PMC](https://europepmc.org/). Quando o resumo não está disponível nessa fonte, consulta a [Crossref](https://www.crossref.org/).
2. [classificar-ods.R](Scripts/classificar-ods.R) utiliza o resumo disponível (ou o título da Sucupira como fallback), detecta localmente textos em inglês (`Scripts/idioma-ods.js` no macOS ou `cld3`), traduz textos em outros idiomas para o inglês via Google Cloud Translation (`cache/ods-ingles.rds`, usando `GL_AUTH` ou `GOOGLE_APPLICATION_CREDENTIALS`) e classifica com `text2sdg::detect_sdg()`, modelo *Ensemble equal*. Consulte o [artigo sobre o text2sdg](https://journal.r-project.org/articles/RJ-2024-005/).
3. [donut-ods.R](Scripts/donut-ods.R) gera a rosca das páginas inicial e ODS. Ambas utilizam a mesma classificação.

**Nenhum ODS identificado** indica que o modelo analisou o texto e não atribuiu um objetivo. Isso não exclui uma contribuição da pesquisa. **Tradução pendente**, **Consulta pendente**, **Falha na consulta**, **Resumo indisponível** e **Título indisponível** indicam que o texto ainda não pôde ser analisado.

## Como gerar o site e os relatórios

Salve seu trabalho e inicie uma sessão nova do R. O primeiro bloco de [1_inicio.Rmd](1_inicio.Rmd) limpa os objetos do ambiente em que é executado. A preparação inicial também consulta serviços externos e gera relatórios. Na ordem de renderização deste projeto, `index.Rmd` vem antes de `ods.Rmd`. Por isso, o segundo comando atualiza a página inicial com a classificação recém-gerada.

```r
# Gerar o site completo e atualizar a página inicial com o cache de ODS mais recente.
rmarkdown::render_site()
rmarkdown::render_site("index.Rmd")
```

O arquivo [_site.yml](_site.yml) define o menu e o diretório de saída `docs/`. Edite os arquivos de origem e renderize novamente para que as alterações permaneçam nas próximas versões.

### Atualizar somente os ODS

Com os dados gerais já preparados por `1_inicio.Rmd`, execute na ordem abaixo. A primeira página grava a classificação em `cache/ods/`. A segunda lê esse resultado para desenhar a rosca e o gráfico de barras.

```r
rmarkdown::render_site("ods.Rmd")
rmarkdown::render_site("index.Rmd")
```

O arquivo `cache/ods-resumos.rds` guarda os resumos por DOI. Sem conexão, a análise usa os textos disponíveis localmente. Quando a rotina de consulta é executada com acesso à internet, ela tenta novamente os registros sem resumo após 30 dias. Se uma nova exportação da Sucupira não aparecer nas tabelas, mova apenas a pasta `cache/ods/` para fora do projeto e repita os dois comandos. Preserve o arquivo de resumos para evitar consultas repetidas.

### Autoavaliação

A etapa inicial identifica os períodos com dados da Sucupira e gera relatórios em HTML e PDF. Para atualizar um único período depois de preparar os dados, use os anos separados por ponto e vírgula no parâmetro `quadrienal.vigente`.

```r
rmarkdown::render(
  "autoavaliacao.Rmd",
  output_format = "all",
  output_file = "autoavaliacao-2021-2024",
  params = list(
    quadrienal.vigente = "2021;2022;2023;2024",
    render_document = TRUE
  )
)
```

Esse comando gera os arquivos na raiz do projeto. Confira a versão em `docs/` antes de publicar. O relatório consolidado tem um documento próprio, [consolidado.Rmd](consolidado.Rmd).

## Publicação no GitHub Pages

Antes de publicar, revise os arquivos que serão enviados ao GitHub, incluindo as planilhas em `PPG/` e as cópias em `docs/PPG/`. O [arquivo .gitignore](.gitignore) exclui `Sucupira/` e `cache/` do controle de versão, mas isso não protege dados reproduzidos nas tabelas ou nos relatórios.

### [**1. Registre uma conta do GitHub**](https://docs.github.com/pt/get-started/signing-up-for-github/signing-up-for-a-new-github-account)

*O GitHub oferece contas pessoais de indivíduos e organizações para que equipes de pessoas trabalhem juntas.*

### [**2. Verifique o endereço de e-mail**](https://docs.github.com/pt/get-started/signing-up-for-github/verifying-your-email-address)

*A verificação do endereço de e-mail principal garante segurança reforçada, permite que a equipe do GitHub auxilie melhor caso você esqueça sua senha e fornece acesso a mais recursos no GitHub.*

### [**3. Crie um repositório**](https://docs.github.com/pt/get-started/quickstart/create-a-repo)

*Para colocar seu projeto no GitHub, você precisará criar um repositório público no qual ele residirá.*

### [**4. Clone um repositório**](https://docs.github.com/pt/repositories/creating-and-managing-repositories/cloning-a-repository)

*Ao criar um repositório no GitHub.com, ele existirá como um repositório remoto. É possível clonar o repositório para criar uma cópia local no seu computador e sincronizar entre os dois locais.*

### [**5. Configure uma fonte de publicação para o site do GitHub Pages**](https://docs.github.com/pt/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)

*Você pode configurar seu site do GitHub Pages para ser publicado quando alterações são enviadas por push a um branch específico ou pode escrever um fluxo de trabalho do GitHub Actions para publicar seu site.*

1.  Acesse o repositório clicando no link.
2.  Clique em “Settings”.
3.  Na barra lateral esquerda, clique em “Pages”.
4.  No item “Build and deployment”, selecione branch -\> “main” e folder -\> “/docs”.
5.  Aguarde alguns instantes e atualize a página.
6.  Copie o link de acesso ao Observatório.

### [**Tutorial**](https://resources.github.com/github-and-rstudio/)

*This tutorial teaches you to create R Markdown documents with RStudio and publish them via GitHub, using GitHub Pages.*

## Atualizações

1. Atualize as planilhas e confira os anos disponíveis. Se precisar recalcular indicadores, mova os caches correspondentes para uma pasta de trabalho fora do repositório antes de renderizar.
2. Gere o site e confira `docs/index.html`, `docs/ods.html` e os relatórios dos períodos alterados. Teste os links do menu e compare as contagens da rosca, das barras e das tabelas.
3. Revise as alterações com `git status` e `git diff`. Inclua os arquivos de origem e os resultados destinados à publicação no mesmo conjunto de alterações.

## Observatórios publicados

### **Modelo**

-   [**Observatório**](https://ferreiraas.github.io/observatorio) \| Modelo para PPGs

### [**UNISUAM**](https://www.unisuam.edu.br) **\| Centro Universitário Augusto Motta**

-   [**Observatório CR**](https://ppgcr-unisuam.github.io/observatoriocr) \| Programa de Pós-graduação em Ciências da Reabilitação
-   [**Observatório DL**](https://ppgdl-unisuam.github.io/observatoriodl) \| Programa de Pós-graduação em Desenvolvimento Local
-   [**Observatório SB**](https://hs.unisuam.edu.br/ppgsb-saude-biopsicossocial) \| Programa de Pós-graduação em Saúde Biopsicossocial

### [**UFC**](https://www.ufc.br) **\| Universidade Federal do Ceará**

-   [**Observatório PPGFisio**](https://ppgfisioufc.github.io/PPGFisio_UFC/) \| Programa de Pós-graduação em Fisioterapia

### [**UFTM-UFU**](https://www.uftm.edu.br) **\| Universidade Federal do Triângulo Mineiro - Universidade Federal de Uberlândia**

-   [**Observatório PPGFisio**](https://ppgfisiouftmufu.github.io/ObservatorioUFTM_UFU/) \| Programa de Pós-graduação em Fisioterapia

### [**UFRN**](https://www.ufrn.br) **\| Universidade Federal do Rio Grande do Norte**

-   [**Observatório UFRN**](https://ppgfisioterapia.github.io/observatorioUFRN/) \| Programa de Pós-graduação em Ciências da Reabilitação

### [**USP**](https://www5.usp.br) **\| Universidade de São Paulo**

-   [**Observatório PPGPosReab**](https://ppgreab.github.io/Observatorio-PPGPosReab-USP/) \| Programa de Pós-graduação em Ciências da Reabilitação
-   **Observatório USP-RP** \| Programa de Pós-graduação em Reabilitação e Desempenho Funcional

### [**IFRJ**](https://www.ifrj.edu.br) **\| Instituto Federal do Rio de Janeiro**

-   [**Observatório PPGCTIS**](https://ppgctis.github.io/ObservatorioCTIS/) \| Programa de Pós-graduação em Ciência, Tecnologia e Inovação em Saúde

### [**UPE**](https://www.upe.br) **\| Universidade de Pernambuco**

-   [**Observatório PPGRDF**](https://ppgrdf-upe.github.io/Observatorio_PPGRDF/) \| Programa de Pós-graduação em Reabilitação e Desempenho Funcional

### [**UFMG**](https://ufmg.br) **\| Universidade Federal de Minas Gerais**

-   **Observatório PPGCR** \| Programa de Pós-graduação em Ciências da Reabilitação

### [**UFF**](https://www.uff.br) **\| Universidade Federal Fluminense**

-   [**Observatório PPGCN**](https://ppgcn-uff.github.io/observatorio/) \| Programa de Pós-graduação em Ciências da Nutrição

### **UFSCar** **\| Universidade Federal de São Carlos**

-   **Observatório UFSCar** \| Programa de Pós-graduação em Fisioterapia

### [**UNIEVANGÉLICA**](https://www4.unievangelica.edu.br) **\| Universidade Evangélica de Goiás**

-   **Observatório PPGCF** \| Programa de Pós-graduação em Ciências Farmacêuticas
-   **Observatório PPGMHR** \| Programa de Pós-graduação em Ciências do Movimento Humano e Reabilitação
-   **Observatório PPGO** \| Programa de Pós-graduação em Odontologia
-   **Observatório PPGSTMA** \| Programa de Pós-graduação em Sociedade, Tecnologia e Meio Ambiente


## **FAQ**

*Como posso contribuir para este projeto?*

-   Você pode [criar um problema](https://docs.github.com/pt/issues/tracking-your-work-with-issues/creating-an-issue)
    ou [clonar o repositório](https://docs.github.com/pt/repositories/creating-and-managing-repositories/cloning-a-repository)
    e me enviar uma [solicitação de pull](https://docs.github.com/pt/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/creating-a-pull-request).

-   Envie um [e-mail](mailto:arthur_sf@icloud.com) para mim com sugestões.

## **Licença**

<div style="text-align: center">
  <p><b>Observatório</b> by <b>Arthur de Sá Ferreira</b> is licensed under an <a rel="license" data-spdx="Apache-2.0" href="https://www.apache.org/licenses/LICENSE-2.0">Apache License 2.0</a></p>
</div>
