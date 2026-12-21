# Mods de Geometry Dash com Geode

Projeto base: [template Geode](../../templates/cpp-geode-mod/src/main.cpp). Build: [workflow](../../workflows/build-geode.md).

## Conceitos

- **Geode** é o carregador; o mod é uma biblioteca nativa num pacote `.geode` (ZIP com `mod.json`, binários e recursos).
- **Bindings** são os endereços e layouts das classes do jogo, por versão e plataforma. Versão errada = crash. O `mod.json` fixa `geode` e `gd`.
- **`$modify`** cria um gancho: seu método roda no lugar do original, e você chama a base para continuar.
- **Cocos2d-x**: árvore de `CCNode` com contagem de referências. `create()` devolve objeto *autorelease*; `addChild` retém.
- **Campos extras** ficam em `struct Fields` e se acessam por `m_fields->`. Nunca declare membro direto na classe modificada.
- **Interface só na thread principal.**

## Exemplo

Requisição presa à vida da tela. Este código foi **compilado** contra o SDK 6.1.0 para Android ARM64; não foi executado no jogo:

```cpp
#include <Geode/Geode.hpp>
#include <Geode/modify/MenuLayer.hpp>
#include <Geode/utils/async.hpp>
#include <Geode/utils/web.hpp>

using namespace geode::prelude;

class $modify(NewsMenuLayer, MenuLayer) {
    struct Fields {
        // Destruído junto com a tela: cancela a requisição pendente.
        async::TaskHolder<web::WebResponse> task;
    };

    bool init() {
        if (!MenuLayer::init()) return false;

        auto req = web::WebRequest();
        req.timeout(asp::Duration::fromSecs(8));
        m_fields->task.spawn(
            req.get("https://example.com/news.json"),
            // O callback roda na thread principal; mexer na interface aqui é seguro.
            [this](web::WebResponse res) {
                if (!res.ok()) return log::warn("news: HTTP {}", res.code());
                auto json = res.json();
                if (json.isErr()) return log::warn("news: {}", json.unwrapErr());
                auto title = json.unwrap()["title"].asString().unwrapOr("");
                if (title.empty() || title.size() > 80) return;

                auto label = CCLabelBMFont::create(title.c_str(), "bigFont.fnt");
                label->setID("news-title"_spr); // _spr prefixa com o ID do mod
                label->setPosition(CCDirector::get()->getWinSize() / 2);
                label->limitLabelWidth(200.f, .5f, .1f);
                this->addChild(label);
            }
        );
        return true;
    }
};
```

## Padrões recomendados

- Ache nós por ID (`getChildByID`) e confira nulo: outros mods mudam a árvore.
- Use *layouts* em vez de posições fixas; teste em telas estreitas e largas.
- Separe lógica de tela: o GeoBR testa física do Arrow, junção de edições e rotas em Linux, sem o jogo.
- Leia `matjson` com `Result`; valide tamanho e tipo de tudo que vem da rede.
- Autoatualização: só HTTPS, com SHA-256 conferido antes de trocar o arquivo.
- Mantenha uma pasta de build por versão de GD e plataforma.

## Erros comuns

- Capturar `this` em callback sem vínculo com a tela: crash ao sair rápido.
- `release()` sem `retain()`, ou guardar `CCNode*` sem `Ref<T>`.
- Não chamar a função original ou ignorar o `false` de `init`.
- Vincular biblioteca de um mod não declarado em `dependencies`: no Android, `library "x.android64.so" not found`. Já aconteceu no GeoBR GDPS 1.0.0.
- `matjson::Value()` é objeto vazio, não `null`; use `matjson::Value(nullptr)`. Também já causou bug no GeoBR.
- NDK r28 com Geode 6: falta `std::atomic_ref`. Use o NDK r29.

## Limitações

- Não há Geometry Dash aqui: compilar prova sintaxe e ligação, não comportamento. Aparência, ganchos e convivência com outros mods exigem aparelho.
- **Política do Geode Index**: o próprio SDK avisa, ao compilar em ambiente de agente, que mods com código majoritariamente gerado por IA são rejeitados no índice oficial. Compilar e distribuir por conta própria continua possível. Leia as [regras](https://docs.geode-sdk.org/mods/guidelines/#rejection-rules) e seja transparente antes de qualquer envio.
- `geode sdk install-binaries` exige um perfil com o jogo; em servidor, [geode.sh](../../scripts/install/geode.sh) baixa o loader do release oficial.

## Referências

- [Documentação do Geode](https://docs.geode-sdk.org/) · [SDK](https://github.com/geode-sdk/geode) · [Bindings](https://github.com/geode-sdk/bindings)
- [Cocos2d-x](https://docs.cocos2d-x.org/) · [CLI](https://github.com/geode-sdk/cli)
