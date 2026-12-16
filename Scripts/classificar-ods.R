# Configure GL_AUTH em ~/.Renviron com o caminho do JSON fora do projeto.
autenticar_ods <- function() {
  if (!requireNamespace("googleLanguageR", quietly = TRUE)) {
    stop("Instale googleLanguageR para detectar o idioma dos textos ODS.")
  }
  chave <- chave_google_ods()
  if (!nzchar(chave) || !file.exists(chave)) {
    stop("Defina GL_AUTH com o caminho do JSON da conta de serviço do Google Cloud.")
  }
  googleLanguageR::gl_auth(path.expand(chave))
}

chave_google_ods <- function() {
  caminhos <- Sys.getenv(c("GL_AUTH", "GOOGLE_APPLICATION_CREDENTIALS"), names = FALSE)
  validos <- nzchar(caminhos) & file.exists(caminhos) & !dir.exists(caminhos)
  if (any(validos)) caminhos[which(validos)[1]] else ""
}

resumos_em_ingles_ods <- function(textos, arquivo = "cache/ods-ingles.rds",
                                  online = curl::has_internet(),
                                  autenticar = autenticar_ods,
                                  detectar = googleLanguageR::gl_translate_detect,
                                  traduzir = googleLanguageR::gl_translate) {
  cache <- if (file.exists(arquivo)) readRDS(arquivo) else
    data.frame(original = character(), idioma = character(), ingles = character())
  resultado <- function() cache$ingles[match(textos, cache$original)]
  novos <- setdiff(textos, cache$original)
  if (!length(novos) || !online) return(resultado())
  if (identical(autenticar, autenticar_ods) && !nzchar(chave_google_ods())) {
    warning("Traduções pendentes. Defina GL_AUTH com o caminho da credencial do Google Cloud.")
    return(resultado())
  }

  autenticar()
  dir.create(dirname(arquivo), recursive = TRUE, showWarnings = FALSE)
  # A divisão em lotes permite retomar do último resultado salvo após erro da API.
  for (lote in split(novos, ceiling(seq_along(novos) / 10))) {
    amostra <- substr(lote, 1, 300)
    idioma <- tryCatch(tolower(trimws(detectar(amostra)$language)), error = function(e) {
      warning("Detecção interrompida. Os lotes salvos serão mantidos. ", conditionMessage(e))
      NULL
    })
    if (is.null(idioma)) break
    if (length(idioma) != length(lote)) stop("Resposta de detecção incompleta.")
    # Para idioma incerto, a tradução usa a detecção automática do texto completo.
    idioma[is.na(idioma) | idioma == ""] <- "und"
    ingles <- lote
    outros <- !grepl("^en(-|$)", idioma)
    if (any(outros)) {
      resposta <- tryCatch(
        traduzir(lote[outros], target = "en", format = "text")$translatedText,
        error = function(e) {
          warning("Tradução interrompida. Os lotes salvos serão mantidos. ", conditionMessage(e))
          NULL
        }
      )
      if (is.null(resposta)) break
      if (length(resposta) != sum(outros) || anyNA(resposta) ||
          any(!nzchar(trimws(resposta)))) {
        stop("Tradução incompleta em um lote de textos ODS.")
      }
      ingles[outros] <- resposta
    }
    cache <- rbind(cache, data.frame(original = lote, idioma = idioma, ingles = ingles))
    saveRDS(cache, arquivo)
  }
  resultado()
}

ingles_local_ods <- function(textos) {
  if (Sys.info()[["sysname"]] == "Darwin" && file.exists("Scripts/idioma-ods.js")) {
    entrada <- tempfile(fileext = ".json")
    on.exit(unlink(entrada), add = TRUE)
    jsonlite::write_json(textos, entrada)
    resposta <- system2("/usr/bin/osascript",
                        c("-l", "JavaScript", "Scripts/idioma-ods.js", shQuote(entrada)),
                        stdout = TRUE)
    return(jsonlite::fromJSON(paste(resposta, collapse = "")))
  }
  if (requireNamespace("cld3", quietly = TRUE)) {
    return(cld3::detect_language(textos) %in% "en")
  }
  rep(FALSE, length(textos))
}

preparar_textos_ods <- function(textos, reconhecer = ingles_local_ods,
                                 traduzir = resumos_em_ingles_ods) {
  unicos <- unique(textos)
  ingles <- tryCatch(reconhecer(unicos), error = function(e) {
    warning("Detecção local indisponível: ", conditionMessage(e))
    rep(FALSE, length(unicos))
  })
  stopifnot(is.logical(ingles), length(ingles) == length(unicos), !anyNA(ingles))
  saida <- unicos
  if (any(!ingles)) saida[!ingles] <- traduzir(unicos[!ingles])
  saida[match(textos, unicos)]
}

classificar_ods <- function(resumos, preparar = preparar_textos_ods) {
  sem_doi <- is.na(resumos$DOI) | !nzchar(trimws(resumos$DOI))
  original <- resumos$resumo
  # Usar o título até que a consulta por DOI forneça um resumo válido.
  sem_resumo <- is.na(original) | !nzchar(trimws(original))
  if ("Título" %in% names(resumos)) {
    titulo <- as.character(resumos$Título)
    usar_titulo <- sem_resumo & !is.na(titulo) & nzchar(trimws(titulo))
    original[usar_titulo] <- titulo[usar_titulo]
    resumos$fonte[usar_titulo] <- "Título (Sucupira)"
  }
  analisar <- !is.na(original) & nzchar(trimws(original))
  resultado <- dplyr::case_when(
    analisar ~ "Nenhum ODS identificado",
    sem_doi ~ "Título indisponível",
    is.na(resumos$falha) ~ "Consulta pendente",
    resumos$falha ~ "Falha na consulta",
    TRUE ~ "Resumo indisponível"
  )
  if (any(analisar)) {
    indices <- which(analisar)
    textos <- preparar(unname(original[indices]))
    if (length(textos) != length(indices)) stop("Número incorreto de textos em inglês.")
    prontos <- !is.na(textos) & nzchar(trimws(textos))
    resultado[indices[!prontos]] <- "Tradução pendente"
    analisar[indices[!prontos]] <- FALSE
    indices <- indices[prontos]
  }
  if (any(analisar)) {
    # A versão 1.1.2 busca os dicionários no pacote anexado.
    library(text2sdg)
    # Os números de documento referem-se apenas ao vetor enviado ao text2sdg.
    hits <- text2sdg::detect_sdg(textos[prontos],
                                 synthetic = "equal", verbose = FALSE)
    por_documento <- split(hits$sdg, hits$document, drop = TRUE)
    for (doc in names(por_documento)) {
      numeros <- sort(unique(as.integer(sub("^SDG-", "", por_documento[[doc]]))))
      resultado[indices[as.integer(doc)]] <- paste("ODS", numeros, collapse = ", ")
    }
  }
  data.frame(id_producao = resumos$id_producao,
             DOI = resumos$DOI, Fonte = ifelse(is.na(resumos$fonte), "—", resumos$fonte),
             ODS = resultado, analisado = analisar)
}
