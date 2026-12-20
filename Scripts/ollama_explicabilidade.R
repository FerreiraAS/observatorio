# Explicabilidade local dos métodos e resultados da autoavaliação via Ollama.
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

explicar_autoavaliacao <- function(
  dados,
  titulo = "",
  metodo = "",
  model_name = Sys.getenv("OLLAMA_MODEL", "qwen2.5vl:7b"),
  base_url = Sys.getenv("OLLAMA_URL", "http://localhost:11434"),
  max_rows = 50L,
  temperature = 0,
  timeout_sec = 120
) {
  if (!is.data.frame(dados) || nrow(dados) == 0L) {
    message("explicar_autoavaliacao: tabela vazia ou inválida; nenhum texto gerado.")
    return(invisible(NULL))
  }

  if (!ollama_disponivel(base_url = base_url)) {
    message("explicar_autoavaliacao: servidor Ollama indisponível em ", base_url, ".")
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
    "Não invente números, tendências ou causas que não estejam nos dados abaixo.",
    "Elabore uma explicação concisa (1 a 2 parágrafos) abordando:",
    "1. o que o indicador/método descrito mede e como interpretar as colunas;",
    "2. os principais resultados, evoluções ou padrões visíveis na tabela (incluindo eventuais lacunas ou valores atípicos).",
    if (nzchar(titulo)) paste0("\nSeção/Indicador: ", titulo) else "",
    if (nzchar(metodo)) paste0("Método: ", metodo) else "",
    paste0("Colunas: ", colunas),
    nota_amostra,
    paste0("Dados (JSON): ", dados_json),
    sep = "\n"
  )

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
