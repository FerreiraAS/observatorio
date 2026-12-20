get_id_metadata <- function(id, subtipo = NULL, produtos.detalhes = NULL, tipo = NULL) {
  vazio <- list(detalhamento = "")

  if (is.null(produtos.detalhes) || !is.data.frame(produtos.detalhes) ||
      is.null(id) || length(id) == 0L || is.na(id)) {
    return(vazio)
  }

  cols_req <- c("ID da Produção", "Item de Detalhamento", "Valor do Item de Detalhamento")
  if (!all(cols_req %in% names(produtos.detalhes))) {
    return(vazio)
  }

  df <- produtos.detalhes[
    !is.na(produtos.detalhes$`ID da Produção`) &
      produtos.detalhes$`ID da Produção` == id,
    ,
    drop = FALSE
  ]
  if (nrow(df) == 0L) return(vazio)
  df <- df[rowSums(!is.na(df)) > 0L, , drop = FALSE]
  if (nrow(df) == 0L) return(vazio)

  itens_norm <- tolower(trimws(as.character(df$`Item de Detalhamento`)))

  # Busca insensível a maiúsculas/minúsculas; aceita aliases em ordem de prioridade
  get_item <- function(...) {
    alvos <- tolower(trimws(c(...)))
    for (alvo in alvos) {
      idx <- !is.na(itens_norm) & itens_norm == alvo
      vals <- trimws(as.character(df$`Valor do Item de Detalhamento`[idx]))
      vals <- unique(vals[!is.na(vals) & nzchar(vals) & toupper(vals) != "NA"])
      if (length(vals) > 0L) return(paste(vals, collapse = "; "))
    }
    ""
  }

  format_doi <- function(doi = get_item("Número do DOI", "URL do DOI")) {
    if (!nzchar(doi)) return("")
    doi_limpo <- sub("^https?://(dx\\.)?doi\\.org/", "", doi, ignore.case = TRUE)
    paste0("DOI: <a href='https://doi.org/", doi_limpo, "' target='_blank'>", doi_limpo, "</a>")
  }

  format_url <- function(url = get_item("URL")) {
    if (!nzchar(url)) return("")
    href <- if (grepl("^https?://", url, ignore.case = TRUE)) url else paste0("https://", url)
    paste0("<a href='", href, "' target='_blank'>", url, "</a>")
  }

  format_paginas <- function(inicial = get_item("Número da página inicial"),
                             final = get_item("Número da página final")) {
    if (nzchar(inicial) && nzchar(final)) paste0("p. ", inicial, "-", final)
    else if (nzchar(inicial)) paste0("p. ", inicial)
    else if (nzchar(final)) paste0("p. ", final)
    else ""
  }

  format_npag <- function(n = get_item("Número de páginas")) {
    if (nzchar(n)) paste0(n, " p.") else ""
  }

  format_pref <- function(prefixo, valor) {
    if (nzchar(valor)) paste0(prefixo, valor) else ""
  }

  juntar <- function(partes) {
    partes <- partes[!is.na(partes) & nzchar(partes)]
    if (length(partes) == 0L) "" else paste(partes, collapse = ", ")
  }

  bold <- function(x) if (nzchar(x)) paste0("<b>", x, "</b>") else ""

  sub_norm <- if (is.null(subtipo) || length(subtipo) == 0L || is.na(subtipo)) {
    ""
  } else {
    toupper(trimws(as.character(subtipo[1])))
  }

  tipo_norm <- if (is.null(tipo) || length(tipo) == 0L || is.na(tipo)) {
    if ("Tipo de Produção" %in% names(df)) {
      vals_t <- unique(toupper(trimws(as.character(df$`Tipo de Produção`))))
      vals_t <- vals_t[!is.na(vals_t) & nzchar(vals_t)]
      if (length(vals_t) > 0L) vals_t[1] else ""
    } else ""
  } else {
    toupper(trimws(as.character(tipo[1])))
  }

  chave <- if (sub_norm == "OUTRO" && nzchar(tipo_norm)) {
    paste0(tipo_norm, "::OUTRO")
  } else {
    sub_norm
  }

  detalhamento <- switch(
    chave,
    # ---- BIBLIOGRÁFICA ----
    "ARTIGO EM PERIÓDICO" = juntar(c(
      bold(toupper(get_item("ISSN / Título do periódico"))),
      format_pref("V. ", get_item("Volume")),
      format_pref("N. ", get_item("Fascículo")),
      format_pref("Série ", get_item("Série")),
      format_paginas(),
      format_doi()
    )),
    "ARTIGO EM JORNAL OU REVISTA" = juntar(c(
      bold(toupper(get_item("Título do jornal ou revista"))),
      format_pref("ISSN: ", get_item("ISSN")),
      get_item("Cidade"),
      get_item("País"),
      get_item("Data"),
      format_paginas(),
      format_doi()
    )),
    "LIVRO" = juntar(c(
      bold(get_item("Título da Obra")),
      format_npag(get_item("Número de páginas da Obra")),
      get_item("Tipo da Contribuição na Obra"),
      format_npag(get_item("Número de Páginas da Contribuição na Obra")),
      get_item("Nome da editora", "Editora"),
      get_item("Cidade da Editora", "Cidade / País"),
      format_pref("ISBN: ", get_item("ISBN")),
      format_url()
    )),
    "TRABALHO EM ANAIS" = juntar(c(
      bold(get_item("Nome do evento")),
      get_item("Título dos Anais"),
      get_item("Cidade do evento"),
      get_item("País"),
      format_pref("Ed. ", get_item("Edição / Número")),
      format_pref("V. ", get_item("Volume")),
      format_pref("N. ", get_item("Fascículo")),
      format_pref("Série ", get_item("Série")),
      format_paginas(),
      format_pref("ISBN/ISSN: ", get_item("ISBN/ISSN")),
      format_url()
    )),
    "TRADUÇÃO" = juntar(c(
      bold(get_item("Autor traduzido")),
      get_item("Nome da editora da tradução"),
      get_item("Cidade da editora"),
      get_item("País"),
      format_pref("Ed. ", get_item("Número da edição ou revisão")),
      format_pref("V. ", get_item("Volume")),
      format_pref("N. ", get_item("Fascículo")),
      format_pref("Série ", get_item("Série")),
      format_npag(),
      get_item("Idioma da Obra Original"),
      get_item("Idioma da Tradução"),
      format_pref("ISBN: ", get_item("ISBN"))
    )),
    "BIBLIOGRÁFICA::OUTRO" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Nome da editora"),
      get_item("Cidade da editora"),
      get_item("País"),
      format_npag(),
      format_pref("ISBN/ISSN: ", get_item("ISBN / ISSN")),
      format_url()
    )),
    # ---- TÉCNICA ----
    "APRESENTAÇÃO DE TRABALHO" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Evento"),
      get_item("Instituição promotora"),
      get_item("Local"),
      get_item("Cidade"),
      get_item("País")
    )),
    "CURSO DE CURTA DURAÇÃO" = juntar(c(
      bold(get_item("Nível")),
      get_item("Participação dos autores"),
      get_item("Instituição promotora ou evento"),
      get_item("Duração"),
      get_item("Local"),
      get_item("Cidade"),
      get_item("País")
    )),
    "DESENVOLVIMENTO DE APLICATIVO" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Plataforma"),
      get_item("Ambiente"),
      get_item("Disponibilidade"),
      get_item("Instituição financiadora"),
      get_item("Registro de Direito Autoral"),
      get_item("País"),
      format_doi()
    )),
    "DESENVOLVIMENTO DE MATERIAL DIDÁTICO E INSTRUCIONAL" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Divulgação"),
      get_item("Idioma"),
      get_item("País"),
      format_doi()
    )),
    "DESENVOLVIMENTO DE PRODUTO" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Tipo"),
      get_item("Disponibilidade"),
      get_item("Instituição financiadora"),
      get_item("Registro da Patente"),
      get_item("Cidade"),
      get_item("País"),
      format_doi()
    )),
    "DESENVOLVIMENTO DE TÉCNICA" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Disponibilidade"),
      get_item("Divulgação"),
      get_item("Instituição financiadora"),
      get_item("Cidade"),
      get_item("País")
    )),
    "EDITORIA" = juntar(c(
      bold(get_item("Natureza")),
      toupper(get_item("Instituição promotora")),
      get_item("Editora"),
      get_item("Tipo"),
      format_npag(),
      get_item("Cidade"),
      get_item("País"),
      format_doi()
    )),
    "ORGANIZAÇÃO DE EVENTO" = juntar(c(
      bold(get_item("Tipo")),
      get_item("Natureza"),
      get_item("Instituição promotora"),
      get_item("Duração"),
      get_item("Local"),
      get_item("Cidade"),
      get_item("País"),
      format_doi()
    )),
    "PATENTE" = juntar(c(
      bold(get_item("Título")),
      get_item("Instituição do Depósito"),
      get_item("Financiador"),
      format_pref("Desenvolvimento: ", get_item("Ano Desenvolvimento")),
      format_pref("Pedido de depósito: ", get_item("Data do Pedido de Depósito")),
      format_pref("Depósito: ", get_item("Data do Depósito")),
      format_pref("Pedido de exame: ", get_item("Data do Pedido de Exame")),
      format_pref("Concessão: ", get_item("Data de Concessão")),
      get_item("País")
    )),
    "PROGRAMA DE RÁDIO OU TV" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Emissora"),
      get_item("Tema"),
      get_item("Data"),
      get_item("Duração"),
      get_item("Cidade"),
      get_item("País"),
      format_doi()
    )),
    "RELATÓRIO DE PESQUISA" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Projeto de Pesquisa"),
      get_item("Instituição promotora"),
      get_item("Instituição financiadora"),
      get_item("Disponibilidade"),
      format_npag(),
      get_item("Cidade"),
      get_item("País"),
      format_doi()
    )),
    "SERVIÇOS TÉCNICOS" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Disponibilidade"),
      get_item("Instituição financiadora"),
      get_item("Duração"),
      format_npag(),
      get_item("Cidade"),
      get_item("País"),
      format_doi()
    )),
    "TÉCNICA::OUTRO" = juntar(c(
      bold(get_item("Natureza")),
      get_item("Instituição Promotora"),
      get_item("Local"),
      get_item("Cidade"),
      get_item("País"),
      format_doi()
    )),
    # Fallback genérico (sem campos PTT) para subtipos ausentes nas planilhas:
    # PARTITURA, CARTAS, MAPAS E SIMILARES, MANUTENÇÃO DE OBRA ARTÍSTICA, MAQUETE
    {
      itens <- unique(df$`Item de Detalhamento`[!is.na(df$`Item de Detalhamento`)])
      itens <- itens[nzchar(trimws(as.character(itens)))]
      itens <- itens[!grepl("^\\(?PTT\\)", trimws(as.character(itens)), ignore.case = TRUE)]
      partes <- vapply(itens, function(nome) {
        val <- get_item(nome)
        if (!nzchar(val)) return("")
        nome_up <- toupper(nome)
        if (grepl("DOI", nome_up)) return(format_doi(val))
        if (nome_up %in% c("URL", "ENDEREÇO ELETRÔNICO", "SITE")) return(format_url(val))
        paste0("<b>", nome, ":</b> ", val)
      }, character(1))
      juntar(partes)
    }
  )

  list(detalhamento = detalhamento)
}
