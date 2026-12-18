-- Inserir a data local da renderização no rodapé de cada página HTML.
function Meta(meta)
  local arquivo = assert(io.open("footer.html", "r"))
  local modelo = arquivo:read("*a")
  arquivo:close()
  local data = os.date('Última atualização em <time datetime="%Y-%m-%d">%d/%m/%Y</time>.')
  local html = modelo:gsub("<!%-%-DATA_RENDERIZACAO%-%->", data)
  meta["include-after"] = pandoc.MetaBlocks({pandoc.RawBlock("html", html)})
  return meta
end
