producao_ods <- function(detalhes, producoes = detalhes) {
  x <- detalhes[detalhes[["Item de Detalhamento"]] %in% c("Número do DOI", "URL do DOI"), ]
  valor <- tolower(trimws(x[["Valor do Item de Detalhamento"]]))
  valor <- gsub("/[[:space:]]+", "/", gsub("%2f", "/", valor, fixed = TRUE))
  x$DOI <- stringr::str_extract(valor, "10[.][0-9]{4,9}/[^[:space:]?#&<>\"]+")
  # Exceções publicadas pela revista (revistas.usp.br/fpusp, artigos 97727 e 88388).
  curtos <- c("10.590/1809-2950/11903021042014", "10.590/1809-2950/66021032014")
  x$DOI[valor %in% curtos] <- valor[valor %in% curtos]
  # Número truncado na Sucupira. A URL informada coincide com openalex.org/W4205583419.
  truncado <- x[["ID da Produção"]] %in% "10923033" & x$DOI %in% "10.15406/mojsm.2020.04.0009"
  x$DOI[truncado] <- "10.15406/mojsm.2020.04.00099"
  dois <- x |>
    dplyr::filter(!is.na(DOI)) |>
    dplyr::arrange(`ID da Produção`, `Item de Detalhamento` != "Número do DOI") |>
    dplyr::distinct(`ID da Produção`, .keep_all = TRUE) |>
    dplyr::select(`ID da Produção`, DOI)

  # Cada ID conta uma vez, inclusive quando o DOI ou o título se repete.
  producoes |>
    dplyr::filter(!is.na(`ID da Produção`), nzchar(trimws(`ID da Produção`))) |>
    dplyr::distinct(`ID da Produção`, .keep_all = TRUE) |>
    dplyr::select(`ID da Produção`, Ano = `Ano da Produção`, Título = `Nome da Produção`,
                  Tipo = `Tipo de Produção`) |>
    dplyr::left_join(dois, by = "ID da Produção") |>
    dplyr::rename(id_producao = `ID da Produção`) |>
    dplyr::arrange(dplyr::desc(Ano), Título)
}

doi_html_ods <- function(doi) {
  ifelse(is.na(doi), "—",
         sprintf('<a href="https://doi.org/%s" target="_blank" rel="noopener">%s</a>',
                 htmltools::htmlEscape(doi, attribute = TRUE), htmltools::htmlEscape(doi)))
}

limpar_resumo <- function(texto) {
  if (!length(texto) || is.na(texto) || !nzchar(trimws(texto))) return(NA_character_)
  texto <- gsub("<[^>]+>", " ", texto)
  texto <- xml2::xml_text(xml2::read_html(paste0("<p>", texto, "</p>"), encoding = "UTF-8"))
  texto <- stringr::str_squish(texto)
  if (nzchar(texto)) texto else NA_character_
}

consultar_ods <- function(dois) {
  dados <- data.frame(DOI = dois, resumo = NA_character_, fonte = NA_character_,
                      falha = FALSE, data = Sys.Date())
  # Busca em lote, sempre associando os resultados pelo DOI retornado.
  registros <- tryCatch({
    resp <- httr::GET("https://www.ebi.ac.uk/europepmc/webservices/rest/search",
      query = list(query = paste(sprintf('DOI:"%s"', dois), collapse = " OR "),
                   resultType = "core", format = "json", pageSize = 100),
      httr::timeout(30))
    httr::stop_for_status(resp)
    resultado <- httr::content(resp, as = "parsed", type = "application/json")
    stopifnot(!is.null(resultado$hitCount))
    resultado$resultList$result
  }, error = function(e) {
    dados$falha <<- TRUE
    NULL
  })
  for (registro in registros) {
    i <- match(tolower(registro$doi), dois)
    if (!length(i) || is.na(i) || !is.na(dados$resumo[i])) next
    dados$resumo[i] <- limpar_resumo(registro$abstractText)
    if (!is.na(dados$resumo[i])) dados$fonte[i] <- "Europe PMC"
  }

  for (i in which(is.na(dados$resumo))) {
    Sys.sleep(0.25)
    resumo <- tryCatch({
      url <- paste0("https://api.crossref.org/works/", curl::curl_escape(dois[i]))
      resp <- httr::GET(url, httr::timeout(15))
      if (httr::status_code(resp) == 404) NA_character_ else {
        httr::stop_for_status(resp)
        obra <- httr::content(resp, as = "parsed", type = "application/json")$message
        stopifnot(identical(tolower(obra$DOI), dois[i]))
        limpar_resumo(obra$abstract)
      }
    }, error = function(e) {
      dados$falha[i] <<- TRUE
      NA_character_
    })
    if (!is.na(resumo)) {
      dados$resumo[i] <- resumo
      dados$fonte[i] <- "Crossref"
    }
  }
  dados$falha[!is.na(dados$resumo)] <- FALSE
  dados
}

resumos_ods <- function(dois, arquivo = "cache/ods-resumos.rds",
                        online = curl::has_internet(), consultar = consultar_ods) {
  dois <- unique(dois[!is.na(dois) & nzchar(trimws(dois))])
  cache <- if (file.exists(arquivo)) readRDS(arquivo) else data.frame()
  if (nrow(cache)) {
    # Reconsultar registros sem resumo após 30 dias.
    manter <- !is.na(cache$resumo) | cache$data > Sys.Date() - 30
    cache <- cache[manter, ]
  }
  pendentes <- setdiff(dois, cache$DOI)
  saida <- data.frame(DOI = dois)
  if (online && length(pendentes)) {
    dir.create(dirname(arquivo), recursive = TRUE, showWarnings = FALSE)
    for (lote in split(pendentes, ceiling(seq_along(pendentes) / 25))) {
      novos <- consultar(lote)
      cache <- dplyr::bind_rows(cache, novos)
      saveRDS(cache[!cache$falha, ], arquivo)
      if (all(novos$falha)) break
    }
  }
  if (!nrow(cache)) {
    saida$resumo <- saida$fonte <- rep(NA_character_, length(dois))
    saida$falha <- rep(NA, length(dois))
    return(saida)
  }
  dplyr::left_join(saida, cache, by = "DOI")
}
