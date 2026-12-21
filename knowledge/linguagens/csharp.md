# C#

.NET para backend e desktop, e Unity para jogos. Nenhum projeto atual do usuário usa C#; este guia existe para projetos futuros.

## Conceitos

- **`class` × `struct`**: referência no heap ou valor copiado. Prefira `readonly record struct` para valores pequenos.
- **`async/await`** devolve a thread durante a espera. `Task` representa trabalho em andamento, não uma thread.
- **LINQ é preguiçoso**: a consulta roda a cada enumeração. `ToList()` materializa.
- **`IDisposable`/`await using`** libera recursos de forma determinística; o GC cuida só da memória.
- **Nullable reference types** (`<Nullable>enable</Nullable>`) avisam sobre nulos na compilação.

## Exemplo

```csharp run
using System.Threading.Channels;

// Produtor/consumidor com fila limitada: quem produz rápido demais espera (backpressure).
static async Task<int> SumAsync(IEnumerable<int> source, int workers, CancellationToken ct)
{
    var channel = Channel.CreateBounded<int>(capacity: 4);
    var total = 0;
    var consumers = Enumerable.Range(0, workers).Select(async _ =>
    {
        await foreach (var n in channel.Reader.ReadAllAsync(ct))
            Interlocked.Add(ref total, n); // += não é atômico
    }).ToArray();                          // sem ToArray o LINQ não iniciaria nada aqui

    foreach (var n in source) await channel.Writer.WriteAsync(n, ct);
    channel.Writer.Complete();
    await Task.WhenAll(consumers);
    return total;
}

static void Check(bool ok, string what) { if (!ok) throw new InvalidOperationException(what); }

Check(await SumAsync(Enumerable.Range(1, 100), 4, CancellationToken.None) == 5050, "soma");

using var cts = new CancellationTokenSource();
cts.Cancel();
try { await SumAsync([1], 1, cts.Token); Check(false, "deveria cancelar"); }
catch (OperationCanceledException) { }

var a = new Score("ana", 10);
Check(a == new Score("ana", 10), "record compara por valor");
Check((a with { Points = 20 }).Points == 20 && a.Points == 10, "with copia");

public readonly record struct Score(string Player, int Points);
```

## Padrões recomendados

- Propague `CancellationToken` até a última chamada de I/O.
- Um `HttpClient` por aplicação, ou `IHttpClientFactory`; criar um por requisição esgota sockets.
- `TreatWarningsAsErrors` e `dotnet format` na CI.
- Em Unity: cache de `GetComponent`, sem alocação em `Update`, física em `FixedUpdate`, `ScriptableObject` para dados.

## Erros comuns

- `.Result` ou `.Wait()` em código assíncrono: deadlock em UI e ASP.NET clássico.
- `async void` fora de manipulador de evento: a exceção derruba o processo.
- Enumerar o mesmo `IEnumerable` duas vezes e repetir a consulta ao banco.
- `==` com objetos do Unity: o operador é sobrecarregado e um objeto destruído "é nulo"; `?.` e `??` ignoram isso.
- `DateTime.Now` em log ou banco; use `DateTimeOffset.UtcNow`.

## Limitações

Unity usa uma versão própria do runtime e do C#, atrás do .NET atual: confira a versão antes de usar sintaxe nova. AOT (iOS, consoles) não aceita geração de código em execução.

## Referências

- [C#](https://learn.microsoft.com/dotnet/csharp/) · [Programação assíncrona](https://learn.microsoft.com/dotnet/csharp/asynchronous-programming/)
- [Channels](https://learn.microsoft.com/dotnet/core/extensions/channels) · [Unity Manual](https://docs.unity3d.com/Manual/index.html)
