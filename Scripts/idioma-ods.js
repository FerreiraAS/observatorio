// Reconhecimento local no macOS, sem enviar o conteúdo a serviços externos.
ObjC.import("NaturalLanguage");
function run(argv) {
  const dados = $.NSData.dataWithContentsOfFile(argv[0]);
  const textos = JSON.parse(ObjC.unwrap($.NSString.alloc.initWithDataEncoding(dados, $.NSUTF8StringEncoding)));
  const detector = $.NLLanguageRecognizer.alloc.init;
  return JSON.stringify(textos.map(function(texto) {
    detector.reset;
    detector.processString(texto);
    const idiomas = ObjC.deepUnwrap(detector.languageHypothesesWithMaximum(3));
    return (idiomas.en || 0) >= 0.90;
  }));
}
