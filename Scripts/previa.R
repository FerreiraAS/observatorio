# Registrar os metadados no cabeçalho e devolver a mesma URL aos botões.
local({
  config <- yaml::read_yaml("_programa.yml")
  base <- paste0(sub("/+$", "", config$href), "/")
  previa <- config$previa
  nome <- if (is.null(previa$observatorio)) "Observatório" else previa$observatorio
  programa <- if (is.null(previa$programa)) "programa de pós-graduação" else previa$programa
  id <- tools::file_path_sans_ext(knitr::current_input())
  pagina <- if (id == "autoavaliacao") params$pagina_html else paste0(id, ".html")
  url <- paste0(base, pagina)

  titulo <- switch(id,
    index = nome,
    ods = "Objetivos de Desenvolvimento Sustentável",
    `1_inicio` = "Preparação dos dados",
    consolidado = "Relatório consolidado",
    as.character(rmarkdown::metadata$title)
  )
  periodo <- ""
  if (id == "autoavaliacao" && grepl("^autoavaliacao-[0-9]{4}-[0-9]{4}\\.html$", pagina)) {
    periodo <- sub("^autoavaliacao-", "", tools::file_path_sans_ext(pagina))
    titulo <- paste(titulo, periodo)
  }
  if (id != "index") titulo <- paste(titulo, nome, sep = " | ")

  descricao <- switch(id,
    index = "Explore os indicadores de formação, pesquisa, produção e impacto do %s.",
    `1_inicio` = "Consulte as etapas de preparação dos dados e dos relatórios do %s.",
    programa = "Conheça as linhas de pesquisa, a estrutura curricular, as bolsas e o processo seletivo do %s.",
    pessoas = "Conheça a equipe, os docentes, os estudantes e os egressos do %s.",
    repositorio = "Consulte as teses e dissertações defendidas no %s.",
    bibliografica = "Consulte os artigos, livros e capítulos publicados por integrantes do %s.",
    tecnica = "Explore os produtos e serviços técnicos desenvolvidos no %s.",
    ods = "Veja como a produção científica do %s se relaciona com os 17 Objetivos de Desenvolvimento Sustentável da Agenda 2030.",
    impactos = "Conheça os impactos educacionais, científicos, tecnológicos, econômicos e socioculturais do %s.",
    destaques = "Conheça as publicações de destaque, os prêmios e as trajetórias de egressos do %s.",
    downloads = "Acesse os documentos e materiais disponíveis para download do %s.",
    consolidado = "Consulte os indicadores e resultados consolidados do %s.",
    autoavaliacao = if (nzchar(periodo)) paste0("Consulte a autoavaliação do %s no período ", periodo, ".") else "Consulte os relatórios de autoavaliação do %s.",
    "Conheça as atividades do %s."
  )
  descricao <- sprintf(descricao, programa)
  imagem <- previa$imagem
  if (is.null(imagem) || !file.exists(imagem)) imagem <- "PPG/Images/logo-programa.png"
  campos <- c("og:type" = "website", "og:locale" = "pt_BR", "og:site_name" = nome,
              "og:title" = titulo, "og:description" = descricao, "og:url" = url,
              "twitter:title" = titulo, "twitter:description" = descricao)
  if (file.exists(imagem)) {
    campos <- c(campos, "og:image" = paste0(base, imagem),
                "twitter:image" = paste0(base, imagem))
  }
  campos <- c(campos, "twitter:card" = if (imagem == "observatorio.png" && file.exists(imagem)) "summary_large_image" else "summary")
  tags <- sprintf('<meta %s="%s" content="%s" />',
                  ifelse(startsWith(names(campos), "og:"), "property", "name"),
                  names(campos), htmltools::htmlEscape(campos, attribute = TRUE))
  knitr::knit_meta_add(list(htmltools::htmlDependency(
    "observatorio-previa", "1.0", src = c(href = "."), head = paste(tags, collapse = "\n")
  )))
  url
})
