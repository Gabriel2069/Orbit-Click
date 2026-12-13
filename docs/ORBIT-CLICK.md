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
