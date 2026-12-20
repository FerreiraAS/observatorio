# Explicabilidade local dos métodos e resultados da autoavaliação via Ollama,
# com cache em disco (cache/ollama/) indexado por hash MD5 dos dados e do prompt.
#
# Pré-requisitos:
#   1. Instalar o Ollama (https://ollama.com/download).
#   2. Baixar o modelo desejado, ex.: ollama pull qwen2.5vl:7b
#   3. Opcionalmente definir no ~/.Renviron:
#        OLLAMA_URL="http://localhost:11434"
#        OLLAMA_MODEL="qwen2.5vl:7b"
#
# Uso em um chunk Rmd:
#   source("Scripts/ollama_explicabilidade.R", local = TRUE)
#   texto <- explicar_autoavaliacao(
#     dados = minha_tabela,
#     titulo = "Produção bibliográfica por estrato Qualis",
#     metodo = "Contagem de artigos únicos por ID da Produção no quadriênio."
#   )
#   if (!is.null(texto)) cat(texto)

ollama_disponivel <- function(
  base_url = Sys.getenv("OLLAMA_URL", "http://localhost:11434"),
  timeout_sec = 3
) {
  url <- sub("/+$", "", base_url)
  tryCatch({
    resp <- httr::GET(url, httr::timeout(timeout_sec))
    httr::status_code(resp) >= 200 && httr::status_code(resp) < 500
  }, error = function(e) FALSE)
}

ollama_cache_key <- function(texto) {
  tmp <- tempfile()
  on.exit(unlink(tmp), add = TRUE)
  writeLines(texto, con = tmp, useBytes = TRUE)
  unname(tools::md5sum(tmp))
}

explicar_autoavaliacao <- function(
  dados,
  titulo = "",
  metodo = "",
  model_name = Sys.getenv("OLLAMA_MODEL", "qwen2.5vl:7b"),
  base_url = Sys.getenv("OLLAMA_URL", "http://localhost:11434"),
  max_rows = 50L,
  temperature = 0,
  timeout_sec = 120,
  cache_dir = "cache/ollama",
  usar_cache = TRUE,
  forcar_atualizacao = FALSE
) {
  if (!is.data.frame(dados) || nrow(dados) == 0L) {
    message("explicar_autoavaliacao: tabela vazia ou inválida; nenhum texto gerado.")
    return(invisible(NULL))
  }

  n_total <- nrow(dados)
  amostra <- utils::head(dados, max_rows)
  colunas <- paste(names(amostra), collapse = ", ")
  dados_json <- as.character(
    jsonlite::toJSON(amostra, auto_unbox = TRUE, dataframe = "rows", na = "null")
  )
  nota_amostra <- if (n_total > max_rows) {
    paste0("Exibindo as primeiras ", max_rows, " de ", n_total, " linhas.")
  } else {
    paste0("Tabela completa com ", n_total, " linhas.")
  }

  prompt <- paste(
    "Responda em português, em texto puro (sem formatação Markdown), de forma objetiva e técnica.",
    "Use exclusivamente as informações fornecidas abaixo. Não invente significados de colunas, unidades de medida, números, tendências ou causas que não estejam explicitamente descritos no campo Método ou presentes em Dados (JSON).",
    "Se o significado de uma coluna não estiver informado em Método, cite-a apenas pelo nome literal, sem especular sobre seu significado ou unidade.",
    "Redija exatamente 1 parágrafo conciso (4 a 6 frases) abordando:",
    "1. o que a tabela mede e como interpretar as colunas segundo o campo Método;",
    "2. os principais valores, variações entre colunas/linhas, lacunas ou padrões visíveis em Dados (JSON), citando apenas números presentes no JSON.",
    if (nzchar(titulo)) paste0("\nSeção/Indicador: ", titulo) else "",
    if (nzchar(metodo)) paste0("Método: ", metodo) else "",
    paste0("Colunas: ", colunas),
    nota_amostra,
    paste0("Dados (JSON): ", dados_json),
    sep = "\n"
  )

  chave <- ollama_cache_key(paste(model_name, temperature, prompt, sep = "\n---\n"))
  cache_file <- file.path(cache_dir, paste0(chave, ".rds"))

  if (usar_cache && !forcar_atualizacao && file.exists(cache_file)) {
    cached <- tryCatch(readRDS(cache_file), error = function(e) NULL)
    if (is.list(cached) && !is.null(cached$texto) && nzchar(cached$texto)) {
      return(cached$texto)
    }
  }

  if (!ollama_disponivel(base_url = base_url)) {
    message("explicar_autoavaliacao: servidor Ollama indisponível em ", base_url, " (sem cache para esta tabela).")
    return(invisible(NULL))
  }

  payload <- list(
    model = model_name,
    prompt = prompt,
    stream = FALSE,
    options = list(temperature = temperature)
  )

  endpoint <- paste0(sub("/+$", "", base_url), "/api/generate")

  tryCatch({
    response <- httr::POST(
      url = endpoint,
      body = jsonlite::toJSON(payload, auto_unbox = TRUE),
      encode = "json",
      httr::content_type_json(),
      httr::timeout(timeout_sec)
    )

    if (httr::status_code(response) != 200L) {
      message(
        "explicar_autoavaliacao: HTTP ", httr::status_code(response),
        " ao consultar ", endpoint, "."
      )
      return(invisible(NULL))
    }

    parsed <- httr::content(response, as = "parsed", encoding = "UTF-8")
    texto <- trimws(as.character(parsed$response %||% ""))
    if (!nzchar(texto)) return(invisible(NULL))

    if (usar_cache) {
      dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
      tryCatch(
        saveRDS(
          list(
            texto = texto,
            model = model_name,
            titulo = titulo,
            metodo = metodo,
            gerado_em = Sys.time()
          ),
          file = cache_file
        ),
        error = function(e) {
          message("explicar_autoavaliacao: não foi possível gravar cache (", conditionMessage(e), ").")
        }
      )
    }

    texto
  }, error = function(e) {
    message("explicar_autoavaliacao: falha na requisição ao Ollama (", conditionMessage(e), ").")
    invisible(NULL)
  })
}

# Compatibilidade caso rlang::`%||%` não esteja anexado no ambiente.
if (!exists("%||%", mode = "function")) {
  `%||%` <- function(x, y) if (is.null(x)) y else x
}
