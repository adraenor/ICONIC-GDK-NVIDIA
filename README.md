<p align="center">
  <img src="docs/logo/iconic-banner.svg" alt="ICONIC" width="760">
</p>

<p align="center">
  <b>The Xbox Series build of the title, running natively on a Windows PC with an NVIDIA RTX card.</b><br>
  DLSS, DLSS frame generation, an in‑game settings menu and a live stats panel.
</p>

<p align="center">
  <b>Same frame rate as VIctory‑NVIDIA. Far fewer hitches.</b>
</p>

<p align="center">
  <a href="#english">English</a> · <a href="#português-br">Português (BR)</a>
</p>

---

## English

> **No game files are in this repository.** You need your own copy of the Xbox Series build `v1.0.2.1`
> (`game_scarlett_master.exe`). See [docs/asset-policy.md](docs/asset-policy.md).

### Why ICONIC

ICONIC is VIctory‑NVIDIA with three changes on top. **The frame rate is about the same (19 to 23 fps rendered). What
changes is how steady it feels.**

| | VIctory‑NVIDIA | ICONIC |
|---|---|---|
| **Missing shader** | the game waits up to 500 ms for each one: in busy places this added up to freezes of almost 8 seconds | waits at most 80 ms, then carries on while it builds: **no multi‑second freezes** |
| **CPU work per frame** | more copying and more waiting between threads | faster memory copies and less lock contention: **steadier frame times** |
| **16 GB cards** | default memory budget | room to keep more on the card (no change on 12 GB cards) |

Everything else is the same: F1 menu, F3 stats, DLSS, frame generation and the shader warm.

### The preset

The settings ICONIC is tuned for, on an RTX 5070 12 GB with a Ryzen 7 9800X3D and 32 GB of RAM:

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
git clone https://github.com/neverresetbr/ICONIC.git
cd ICONIC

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
- After changing something in F1, close the game with Alt+F4 and start it again. Choices are kept in
  `%LOCALAPPDATA%\victory\victory-settings.txt`.
- Logs: `%LOCALAPPDATA%\victory\logs`. Saves: `%LOCALAPPDATA%\victory\data`.

### Fewer hitches: warm the shaders

After a first session, build every pipeline the game has asked for before you play again:

```powershell
.\target\release\victory.exe warm --used
```

A full warm takes about half an hour and keeps the CPU busy. It only needs to run again after a driver update or a
change to the shader translator.

### Known issues

- Rooms with little direct light can look dark while ray tracing is off.
- Fast camera moves can smear at low frame rates.
- Controller: buttons can stay "held" for a moment when the game hitches.
- Ray tracing together with frame generation does not work yet.

---

## Português (BR)

> **Nenhum arquivo do jogo está neste repositório.** Você precisa da sua própria cópia da versão de Xbox Series
> `v1.0.2.1` (`game_scarlett_master.exe`). Veja [docs/asset-policy.md](docs/asset-policy.md).

### Por que o ICONIC

O ICONIC é o VIctory‑NVIDIA com três mudanças por cima. **O fps é praticamente o mesmo (19 a 23 desenhados). O que
muda é a estabilidade.**

| | VIctory‑NVIDIA | ICONIC |
|---|---|---|
| **Shader que falta** | o jogo espera até 500 ms por cada um: em lugares cheios isso somava travadas de quase 8 segundos | espera no máximo 80 ms e segue enquanto ele é montado: **sem travadas de vários segundos** |
| **Trabalho do processador por quadro** | mais cópias e mais espera entre as partes do programa | cópias de memória mais rápidas e menos disputa: **quadros mais regulares** |
| **Placas de 16 GB** | orçamento de memória padrão | espaço para guardar mais coisa na placa (nada muda em placas de 12 GB) |

O resto é igual: menu F1, painel F3, DLSS, geração de quadros e o warm dos shaders.

### O preset

As configurações para as quais o ICONIC foi ajustado, numa RTX 5070 12 GB com Ryzen 7 9800X3D e 32 GB de RAM:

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
git clone https://github.com/neverresetbr/ICONIC.git
cd ICONIC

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

### Menos engasgos: o warm dos shaders

Depois da primeira partida, monte todos os pipelines que o jogo já pediu antes de jogar de novo:

```powershell
.\target\release\victory.exe warm --used
```

Um warm completo leva uma meia hora e deixa o processador ocupado. Só precisa rodar de novo depois de atualizar o
driver ou de mudar o tradutor de shaders.

### Problemas conhecidos

- Lugares com pouca luz direta podem ficar escuros enquanto o ray tracing está desligado.
- Movimentos rápidos de câmera podem borrar com fps baixo.
- Controle: os botões podem ficar "presos" por um instante quando o jogo engasga.
- Ray tracing junto com a geração de quadros ainda não funciona.

---

<p align="center"><sub>GPL‑3.0‑or‑later · see <a href="LICENSE">LICENSE</a></sub></p>
