<p align="center">
  <img src="docs/logo/iconic-banner.svg" alt="ICONIC" width="760">
</p>

<p align="center">
  <b>The Xbox Series build of the title, running natively on a Windows PC with an NVIDIA RTX card.</b><br>
  DLSS, DLSS frame generation, an in‑game settings menu and a live stats panel.
</p>

<p align="center">
  <b>Made for NVIDIA RTX cards</b> · runs the title's Microsoft GDK (Xbox) build
</p>

<p align="center">
  <b>Free from Stutters</b>
</p>

> [!IMPORTANT]
> **Do the warm and the shader preload before you play** ([how](#️-strongly-recommended-the-warm-and-the-shader-preload)).
> The preset below is tuned for my PC (RTX 5070 12 GB · Ryzen 7 9800X3D · 32 GB).

<p align="center">
  <a href="#english">English</a> · <a href="#português-br">Português (BR)</a>
</p>

---

## English

> **No game files are in this repository.** You need your own copy of the Xbox Series build `v1.0.2.1`
> (`game_scarlett_master.exe`). See [docs/asset-policy.md](docs/asset-policy.md).

### What it is

The title on Xbox Series is a **Microsoft GDK** game: it is built against the GDK's Xbox runtime (XGameRuntime, its
Direct3D 12 for Xbox, its file and save services). ICONIC loads that build on Windows and provides those GDK pieces
itself, translating the console's shaders and Direct3D 12 calls to the PC's.

**ICONIC is made for NVIDIA RTX cards.** DLSS and DLSS frame generation are NVIDIA only (frame generation needs an
RTX 40 or newer), and every speed change was measured on NVIDIA. Other cards (AMD, older NVIDIA) may start, with
AMD FSR 3 frame generation at most 2x in place of DLSS, but they are untested here.

### Why ICONIC

ICONIC is VIctory‑NVIDIA with three changes on top. **The frame rate is about the same (19 to 23 fps rendered). What
changes is how steady it feels.**

| | VIctory‑NVIDIA | ICONIC |
|---|---|---|
| **Missing shader** | the game waits up to 500 ms for each one: in busy places this added up to freezes of almost 8 seconds | waits at most 80 ms, then carries on while it builds: **no multi‑second freezes** |
| **CPU work per frame** | more copying and more waiting between threads | faster memory copies and less lock contention: **steadier frame times** |
| **16 GB cards** | default memory budget | room to keep more on the card (no change on 12 GB cards) |

Everything else is the same: F1 menu, F3 stats, DLSS, frame generation and the shader warm.

### The preset (for my PC)

> **These settings are for my specs:** NVIDIA RTX 5070 12 GB · AMD Ryzen 7 9800X3D · 32 GB DDR5 · 4K monitor at 60 Hz.
> On other hardware they are a starting point, not a rule: a card with less memory or a PC with less RAM will likely
> need the Series S profile, and a stronger card can try DLSS Quality.

| F1 setting | Value |
|---|---|
| Console | Series X |
| Series X picture | 1080p to 1440p |
| DLSS | Performance |
| Frame generation | 2x |
| Frame rate cap | 30 |
| Fullscreen | On |

Measured over 23 minutes of open world play: about **19 fps rendered** (15 to 28) and about **39 shown** with frame
generation, no crash. With 32 GB of RAM the Series X profile is tight: keep the browser and other heavy programs
closed while you play.

### Requirements

| | |
|---|---|
| OS | Windows 10 or 11, x64 |
| CPU | x86‑64 with AVX2 |
| GPU | NVIDIA RTX, recent driver. Frame generation needs RTX 40 or later and hardware accelerated GPU scheduling |
| RAM | 32 GB or more |
| Build tools | [Rust](https://rustup.rs) (the version is pinned in `rust-toolchain.toml`) and Visual Studio Build Tools with *Desktop development with C++* |
| Game | your own dump of the Xbox Series build `v1.0.2.1` |

### Build

```powershell
git clone https://github.com/neverresetbr/ICONIC-GDK-NVIDIA.git
cd ICONIC-GDK-NVIDIA

# point victory.toml (git-ignored) at your dump, outside this folder
copy victory.example.toml victory.toml

# once: NVIDIA's DLSS and frame generation files (about 70 MB, from NVIDIA's own GitHub)
.\Get-NVIDIA-DLSS.cmd

$env:RUSTFLAGS = "-C target-cpu=native"
cargo build --release -p victory
```

The program is `target\release\victory.exe`.

### Play

```powershell
.\target\release\victory.exe play "D:\Games\YourDump\game_scarlett_master.exe"
```

- **First start of a new build:** the game restarts by itself once, about 30 seconds after you reach the world. A new
  build's first run otherwise stays at about 14 fps. Later starts go straight in.
- **F1** opens the settings menu (arrows pick and change, Enter saves). **F3** shows the stats panel.
- **F4** opens the optional [story-mode mod menu](docs/mod-menu.md).
- After changing something in F1, close the game with Alt+F4 and start it again. Choices are kept in
  `%LOCALAPPDATA%\victory\victory-settings.txt`.
- Logs: `%LOCALAPPDATA%\victory\logs`. Saves: `%LOCALAPPDATA%\victory\data`.

### ⚠️ Strongly recommended: the warm and the shader preload

**Do not skip these two.** Without them the game builds its shaders while you play: black screens, stutter and
multi‑second hitches in every new place. With them, it plays smoothly from the start.

**1. The warm** (once, after your first session). It builds every pipeline the game has already asked for:

```powershell
.\target\release\victory.exe warm --used
```

It takes about half an hour and keeps the CPU near 100 %. Run it again after a driver update or after rebuilding
ICONIC with a change to the shader translator.

**2. The shader preload** (in game). Press **F1** and choose **PRELOAD SHADERS**, or start with `--preload`:

```powershell
.\target\release\victory.exe play "D:\Games\YourDump\game_scarlett_master.exe" --preload
```

It translates every shader before the title starts. The first time takes a while; after that it is quick.

Do the warm first, then play with the preload. The numbers above were measured after a full warm.

### Known issues

- Rooms with little direct light can look dark while ray tracing is off.
- Fast camera moves can smear at low frame rates.
- Controller: buttons can stay "held" for a moment when the game hitches.
- Ray tracing together with frame generation does not work yet.

---

## Português (BR)

> [!IMPORTANT]
> **Faça o warm e o preload dos shaders antes de jogar** ([como](#️-recomendadíssimo-o-warm-e-o-preload-dos-shaders)).
> O preset abaixo é para o meu PC (RTX 5070 12 GB · Ryzen 7 9800X3D · 32 GB).

> **Nenhum arquivo do jogo está neste repositório.** Você precisa da sua própria cópia da versão de Xbox Series
> `v1.0.2.1` (`game_scarlett_master.exe`). Veja [docs/asset-policy.md](docs/asset-policy.md).

### O que é

No Xbox Series, o jogo é um título do **Microsoft GDK**: ele é feito sobre o runtime de Xbox do GDK (XGameRuntime, o
Direct3D 12 do Xbox, os serviços de arquivos e saves). O ICONIC carrega essa versão no Windows e fornece ele mesmo
essas partes do GDK, traduzindo os shaders e as chamadas de Direct3D 12 do console para as do PC.

**O ICONIC é feito para placas NVIDIA RTX.** DLSS e a geração de quadros DLSS são só da NVIDIA (a geração precisa
de RTX 40 ou mais nova), e todas as melhorias de velocidade foram medidas em NVIDIA. Outras placas (AMD, NVIDIA mais
antigas) podem até abrir, com a geração FSR 3 da AMD (no máximo 2x) no lugar do DLSS, mas não foram testadas aqui.

### Por que o ICONIC

O ICONIC é o VIctory‑NVIDIA com três mudanças por cima. **O fps é praticamente o mesmo (19 a 23 desenhados). O que
muda é a estabilidade.**

| | VIctory‑NVIDIA | ICONIC |
|---|---|---|
| **Shader que falta** | o jogo espera até 500 ms por cada um: em lugares cheios isso somava travadas de quase 8 segundos | espera no máximo 80 ms e segue enquanto ele é montado: **sem travadas de vários segundos** |
| **Trabalho do processador por quadro** | mais cópias e mais espera entre as partes do programa | cópias de memória mais rápidas e menos disputa: **quadros mais regulares** |
| **Placas de 16 GB** | orçamento de memória padrão | espaço para guardar mais coisa na placa (nada muda em placas de 12 GB) |

O resto é igual: menu F1, painel F3, DLSS, geração de quadros e o warm dos shaders.

### O preset (para o meu PC)

> **Estas configurações são para as minhas specs:** NVIDIA RTX 5070 12 GB · AMD Ryzen 7 9800X3D · 32 GB DDR5 · monitor 4K
> de 60 Hz. Em outro hardware elas são um ponto de partida, não uma regra: uma placa com menos memória ou um PC com
> menos RAM provavelmente vai precisar do perfil Series S, e uma placa mais forte pode tentar DLSS Quality.

| Opção do F1 | Valor |
|---|---|
| Console | Series X |
| Imagem do Series X | 1080p para 1440p |
| DLSS | Performance |
| Geração de quadros | 2x |
| Limite de fps | 30 |
| Tela cheia | Ligada |

Medido em 23 minutos de mundo aberto: uns **19 fps desenhados** (de 15 a 28) e uns **39 na tela** com a geração de
quadros, sem queda. Com 32 GB de RAM o perfil Series X fica apertado: deixe o navegador e outros programas pesados
fechados enquanto joga.

### Requisitos

| | |
|---|---|
| Sistema | Windows 10 ou 11, 64 bits |
| Processador | x86‑64 com AVX2 |
| Placa | NVIDIA RTX, driver recente. A geração de quadros precisa de RTX 40 ou mais nova e do agendamento de GPU acelerado por hardware |
| RAM | 32 GB ou mais |
| Para compilar | [Rust](https://rustup.rs) (a versão fica fixa no `rust-toolchain.toml`) e o Visual Studio Build Tools com *Desenvolvimento para desktop com C++* |
| Jogo | a sua própria cópia da versão de Xbox Series `v1.0.2.1` |

### Compilar

```powershell
git clone https://github.com/neverresetbr/ICONIC-GDK-NVIDIA.git
cd ICONIC-GDK-NVIDIA

# aponte o victory.toml (fora do git) para a sua cópia, fora desta pasta
copy victory.example.toml victory.toml

# uma vez: os arquivos de DLSS e geração de quadros da NVIDIA (uns 70 MB, do GitHub da própria NVIDIA)
.\Get-NVIDIA-DLSS.cmd

$env:RUSTFLAGS = "-C target-cpu=native"
cargo build --release -p victory
```

O programa fica em `target\release\victory.exe`.

### Jogar

```powershell
.\target\release\victory.exe play "D:\Jogos\SuaCopia\game_scarlett_master.exe"
```

- **Primeira vez de uma versão nova:** o jogo reinicia sozinho uma vez, uns 30 segundos depois de chegar ao mundo.
  Sem isso, a primeira partida de uma versão nova fica em uns 14 fps. Das seguintes em diante ele entra direto.
- **F1** abre o menu de configurações (setas escolhem e mudam, Enter salva). **F3** mostra o painel de números.
- Depois de mudar algo no F1, feche o jogo com Alt+F4 e abra de novo. As escolhas ficam em
  `%LOCALAPPDATA%\victory\victory-settings.txt`.
- Logs: `%LOCALAPPDATA%\victory\logs`. Saves: `%LOCALAPPDATA%\victory\data`.

### ⚠️ Recomendadíssimo: o warm e o preload dos shaders

**Não pule estes dois.** Sem eles o jogo monta os shaders enquanto você joga: tela preta, engasgos e travadas de
vários segundos em cada lugar novo. Com eles, roda liso desde o começo.

**1. O warm** (uma vez, depois da primeira partida). Ele monta todos os pipelines que o jogo já pediu:

```powershell
.\target\release\victory.exe warm --used
```

Leva uma meia hora e deixa o processador perto de 100 %. Rode de novo depois de atualizar o driver ou de recompilar
o ICONIC com mudança no tradutor de shaders.

**2. O preload dos shaders** (no jogo). Aperte **F1** e escolha **PRELOAD SHADERS**, ou abra com `--preload`:

```powershell
.\target\release\victory.exe play "D:\Jogos\SuaCopia\game_scarlett_master.exe" --preload
```

Ele traduz todos os shaders antes de o jogo começar. Na primeira vez demora; depois é rápido.

Faça o warm primeiro e depois jogue com o preload. Os números acima foram medidos depois de um warm completo.

### Problemas conhecidos

- Lugares com pouca luz direta podem ficar escuros enquanto o ray tracing está desligado.
- Movimentos rápidos de câmera podem borrar com fps baixo.
- Controle: os botões podem ficar "presos" por um instante quando o jogo engasga.
- Ray tracing junto com a geração de quadros ainda não funciona.

---

<p align="center"><sub>Built on the work of the VIctory team · Feito sobre o trabalho do time VIctory</sub></p>
<p align="center"><sub>GPL‑3.0‑or‑later · see <a href="LICENSE">LICENSE</a></sub></p>
