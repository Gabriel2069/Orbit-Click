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
