# Orbit Click · revisão 1.3.0

Derivado de MagicClick 1.2.0, de Razvan Tanase (MIT). Base: da2a1ca22b5251877ab01ee205ed9c25ae987eb5.

- Interface e textos de operação em português brasileiro; demonstrações promocionais e documentação upstream permanecem em inglês.
- Navegação por áreas, aparência Sistema / Midnight / Claro, monitor de gestos e perfis rápidos.
- Perfis Cotidiano, Precisão e Jogos, sem alteração de atalhos existentes.
- Marca orbital própria, ícone de menu template e ICNS transparente gerado no build.
- Identificador de bundle separado para não reutilizar a identidade de assinatura upstream. Nome físico e executável MagicClick preservados para compatibilidade com scripts. Uma instalação local no caminho anterior pode substituir a versão original; o novo bundle precisa de autorização de Acessibilidade própria.
- O motor de eventos permanece funcionalmente inalterado (apenas mensagens traduzidas).

## Validação pendente

Compilação no macOS, assinatura, teste com Magic Mouse, permissões e inspeção da aparência clara/escura. Não publicar um binário antes dessas provas.

```sh
./scripts/build.sh
```

Após validar, execute `./scripts/build.sh install` se desejar substituir a instalação local no caminho ~/Applications/MagicClick.app.

## 1.3.1 · Refinamento e leveza

- Símbolo fechado com silhueta de mouse e divisão de toque orbital; geometria igual no SVG, menu, interface e ICNS.
- Superfícies opacas claras/escuras, sem blur de materiais ou órbitas decorativas, janela menor e monitor sem sombras por dedo.
- Monitor ativo só na página correspondente e com janela em foco; 24 Hz no máximo durante movimento, liberação imediata dos dedos e coalescência de entregas; quadros iguais não são publicados.
- Janela de ajustes liberada ao fechar; verificações de permissão a cada 5 s com tolerância e atualização ao voltar ao foco.
- Spotlight fecha e libera overlays quando desligado; alterações de displays não os criam enquanto invisível.
- Perfil rápido persiste/aplica uma vez, sem modificar os atalhos.

Verificar em macOS: build, ícone em 16/18 px, mudança de aparência, foco/minimização/fechamento, gestos, Spotlight liga/desliga e captura. Comparar CPU e memória física com Monitor de Atividade, em repouso e durante gestos, com a mesma configuração. Não há números de economia medidos ainda.

## 1.4.0 · Atualizações

Busca automática diária (timer leve de 6 h, verificação limitada a uma vez por dia) ou manual no menu/Ajustes. O usuário aprova instalação e reinício. O ZIP vem exclusivamente da release estável deste fork, com SHA-256 informado pela API GitHub, tamanho, versão, bundle ID e assinatura verificados. O GitHub/TLS é a raiz de confiança; assinatura ad hoc não comprova a identidade do editor independentemente. Helper local substitui a instalação na mesma pasta com backup e restauração em caso de falha de troca/abertura. Não usa sudo nem modifica preferências. A pasta precisa ser gravável. Acessibilidade pode precisar ser renovada após atualizações ad hoc. Workflow publica DMG universal, ZIP e checksums apenas após compilação e verificações de pacote. Teste real entre versões ainda necessário.

### Correção de distribuição

Repositório renomeado para Gabriel2069/Orbit-Click. URLs de atualização e condição de publicação corrigidas. Execução 49148238895 cancelada sem runner atribuído ou etapas executadas. Novo build universal solicitado em fila macos-15-intel. A compilação não foi validada ainda.

### Correção da compilação universal

Job 151197788715: runner Intel iniciou, checkout e plist passaram, SwiftPM/XCBuild falhou com `SWIFT_VERSION '' is unsupported` e tarefas duplicadas. Build de distribuição agora compila arm64 e x86_64 separadamente via swiftc, com Swift 5 explícito e alvo macOS 14; lipo reúne e verifica ambos os binários. Manifesto SwiftPM usa modo de linguagem no nível do pacote. Etapas de CI separadas para diagnóstico. Nenhuma verificação de código/empacotamento foi removida.

### Correção da verificação lipo

Execução 49151245074, job 151198387940: pré-validação passou e swiftc compilou arm64 e x86_64, com apenas avisos de isolamento de actor em código de demonstração. A união dos binários não apresentou erro; a verificação subsequente falhou porque o caminho do arquivo vinha depois de -verify_arch e foi interpretado como arquitetura. Corrigida a ordem em ambos os comandos de verificação, conforme uso emitido pelo lipo do Xcode 16.4. Assinatura, ícone, DMG e publicação ainda dependem da execução subsequente.

## 1.5.0 · Orbit Midnight Glass

Revisual da janela, preservando Engine, Multitouch, Spotlight, AppModel, atualizador, bundle ID e símbolo aprovado. Navegação agrupada e flutuante, hero de Magic Mouse com monitor real, perfis em cartões, módulos de gestos e cursor, controles existentes em painéis. Componentes SwiftUI reutilizáveis em OrbitMidnight.swift, paleta canônica Deck (#0c101b, #101826, #23354d, #a7c9f6), materiais nativos apenas na sidebar e hero e fallback de transparência reduzida. Não usa API glassEffect do SDK 26, para manter o build macOS 14+/Xcode 16.4 e evitar uma mudança de toolchain. Nenhum timer ou serviço de fundo adicionado. Aparência Sistema/Midnight/Claro e todos os bindings preservados. Build/release já aprovado na 1.4.0 é mantido; validação física e comparação de consumo não realizadas.

## 1.5.1 · Midnight Motion

Acabamento visual da 1.5.0: hover com iluminação e borda, feedback de pressão, transição breve de página com retorno ao início da rolagem, indicador de seleção deslizante e confirmação animada dos perfis. Respeita Reduzir Movimento; não adiciona animações recorrentes. Cartões mais concisos, alerta de dois dedos separado do seletor, Atualizações em painel dedicado, prévia do cursor usa cor/estilo/opacidade configurados e recorte de destaque. Motor, atualizador e pipeline de release preservados. Validação física pendente.

## 1.5.2 · Midnight Finish

Acabamento final de interface: casca óptica do mouse em Canvas (metal, vidro e reflexos), marcação de toque com anéis, iluminação estática das superfícies, ícones com relevo sutil, hovers com reflexo direcional, transição de página de 260 ms e seleção com mola amortecida. Controles de atalhos e valores padronizados; destaque do cursor separado de atalhos e monitores. Mantém transparência/movimento reduzidos, controles e preferências existentes, sem recursos externos ou animações recorrentes. Engine, AppModel, Multitouch, updater e pipeline de publicação intactos. Validação visual física e consumo não medidos; acabamento aproxima a referência CleanMyMac sem alegação de equivalência comprovada.

## 1.5.3 · Menu superior

Adaptação visual do menu nativo AppKit conforme Orbit Deck, referência `570028319f233a65bafbeeb7720594132533cfb2`, `agent/PhoneBox.Agent/Unix/MacMenuBar.cs`. SF Symbols monocromáticos template, estado com símbolo, versão no cabeçalho e quatro divisórias nativas entre estado, ajustes, controles/perfis, atualização e encerramento. Preserva ações, checks, atalhos, símbolo da barra superior e interface Midnight aprovada. Sem timers ou dependências adicionais. Verificação de compilação e pacote pelo pipeline existente; inspeção física pendente.

## 1.5.4 · Robustez do atualizador

A 1.5.3 foi publicada com sucesso e os três assets tinham digest e estado uploaded na consulta posterior. A causa exata do erro observado pelo usuário não foi reproduzida; exposição parcial de release e cache eram fragilidades identificadas. Agora o pipeline cria draft, envia e verifica tamanho, SHA-256 e estado dos três assets antes de promover a latest. O atualizador consulta sem cache e com versão explícita da API, diferencia erro HTTP, pacote ausente e checksum inválido, só marca consulta bem-sucedida após metadados válidos e oferece acesso às releases oficiais. Fallback de manifesto somente com SHA-256 do próprio manifesto verificado pela API; SHA-256 do ZIP, identidade e assinatura continuam obrigatórios. Nenhuma alteração visual ou de motor. A atualização física a partir de versão anterior continua a requerer confirmação no Mac.
