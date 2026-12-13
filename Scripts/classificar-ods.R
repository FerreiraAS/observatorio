classificar_ods <- function(resumos) {
  analisar <- !is.na(resumos$resumo) & nzchar(trimws(resumos$resumo))
  resultado <- dplyr::case_when(
    analisar ~ "Nenhum ODS identificado",
    is.na(resumos$falha) ~ "Consulta pendente",
    resumos$falha ~ "Falha na consulta",
    TRUE ~ "Resumo indisponível"
  )
  if (any(analisar)) {
    # A versão 1.1.2 busca os dicionários no pacote anexado.
    library(text2sdg)
    # Os números de documento referem-se apenas ao vetor enviado ao text2sdg.
    indices <- which(analisar)
    hits <- text2sdg::detect_sdg(unname(resumos$resumo[indices]),
                                 synthetic = "equal", verbose = FALSE)
    por_documento <- split(hits$sdg, hits$document, drop = TRUE)
    for (doc in names(por_documento)) {
      numeros <- sort(unique(as.integer(sub("^SDG-", "", por_documento[[doc]]))))
      resultado[indices[as.integer(doc)]] <- paste("ODS", numeros, collapse = ", ")
    }
  }
  data.frame(DOI = resumos$DOI, Fonte = ifelse(is.na(resumos$fonte), "—", resumos$fonte),
             ODS = resultado, analisado = analisar)
}
