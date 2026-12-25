# Como eu faço as cenas animadas

*[Read it in English](animated-scenes.md)*

Foi assim que fiz o ceifador, o dragão e o kraken. Tudo roda no meu próprio PC, com modelos gratuitos. A página acompanha o ceifador do começo ao fim, e as descrições dos outros dois estão no final.

![O ceifador pronto, com os números em cima](images/grim-reaper.webp)

## O que eu uso

| Ferramenta | O que faz |
|---|---|
| Claude Code | escreve as descrições a partir da minha ideia e aciona todo o resto por um script meu |
| [Pinokio](https://pinokio.co) | instala e abre o ComfyUI |
| [ComfyUI](https://www.comfy.org/download) | roda os modelos |
| Z-Image-Turbo | desenha a imagem, em 8 passos |
| Wan 2.2 14B | faz a imagem se mexer, em 4 passos, com o acelerador lightx2v |
| RIFE | cria quadros a mais, para o movimento ficar suave |
| ffmpeg | junta os vídeos. Ele já vem com o TURZX |

Antes de gastar tempo com o vídeo, olho a imagem com os números em cima. Se algo ficou difícil de ler, mudo a imagem primeiro.

O meu script não está neste projeto. Os passos abaixo fazem a mesma coisa à mão, na tela do ComfyUI. Para escrever as descrições, use a IA que quiser ou escreva você mesmo.

## Antes de começar

**Precisa de uma placa de vídeo com bastante memória.** A minha tem 16 GB. Nela, cada imagem levou uns 20 segundos e cada vídeo pronto uns 3 minutos. Os modelos também ocupam muitos gigabytes no disco.

**Não tem uma placa assim?** Qualquer serviço que transforme imagem em vídeo também serve. Peça câmera parada, baixe o vídeo e solte na página do montador. A cena pode dar um pulo quando recomeça, e é só isso que você perde. Também dá para usar os três vídeos prontos que vêm com o projeto.

**Instale o ComfyUI.** É o programa gratuito que roda os modelos. Ele está no [site oficial](https://www.comfy.org/download) ou, como eu fiz, no [Pinokio](https://pinokio.co), que instala tudo para você. Os guias indicados abaixo dizem quais arquivos baixar e onde colocar.

As descrições ficam em inglês porque foi assim que usei.

## 1. Desenhar a imagem

No ComfyUI, abra o modelo pronto **Z-Image-Turbo** ([guia e arquivos, em inglês](https://docs.comfy.org/tutorials/image/z-image/z-image-turbo)). Ponha o tamanho **1920 x 480** e cole a descrição. Esta é a do ceifador, com seed 13:

```text
Photorealistic cinematic 3D render, dark fantasy environment, macabre and epic, Unreal Engine 5 quality. Ultra wide panoramic frame with very deep perspective. A colossal grim reaper in a torn black hooded cloak towers over an endless field of tombstones, bright emerald green soul fire burning inside its skull and eyes, holding a gigantic curved scythe, streams of glowing green ghosts spiraling up from the graves toward its hand. Strict palette: emerald green and pale bone white on black. The main subject stands in the exact center of the picture. The far left and far right are calm, dark and smoky, almost black. Volumetric light, thick atmosphere, pure black shadows, high contrast, razor sharp details.
```

O que aprendi sobre descrições:

- Peça um quadro bem largo ("ultra wide panoramic frame"), com o assunto no centro e as laterais escuras e calmas. É nas laterais que ficam os números.
- Diga só o que você quer ver. Este modelo costuma ignorar o que você pede para não aparecer.
- Se a imagem já tem raio, ele fica aceso o vídeo inteiro. Peça o raio no movimento, como no kraken.

Também dá para partir de uma imagem que você já tem. Corte antes para 1920 x 480.

## 2. Fazer a imagem se mexer

Abra o modelo pronto **Wan2.2 14B I2V** ([guia e arquivos, em inglês](https://docs.comfy.org/tutorials/video/wan/wan2_2)). Ele transforma imagem em vídeo. O mesmo guia tem um modelo menor, de 5B, para placas de 8 GB, que não testei.

- Imagem: a do passo 1
- Tamanho: 1536 x 384
- Duração: 81 quadros, uns 5 segundos

O movimento do ceifador:

```text
Static camera. The grim reaper swings its gigantic scythe slowly from side to side, its torn cloak whips in the wind, streams of glowing green ghosts spiral fast around it, green soul fire blazes, thick fog flows between the tombstones.
```

Comece com "Static camera." (câmera parada) e peça movimento forte. Funciona melhor o que se mexe sozinho: fogo, fumaça, água, neve, asas e tecido.

Salve o vídeo como `part1.mp4`. Depois pegue o último quadro dele. Abra o PowerShell na pasta do vídeo e rode isto, com o caminho do seu TURZX:

```powershell
& "C:\TURZX-V3.1.0-ENG\ffmpeg.exe" -sseof -0.2 -i part1.mp4 -update 1 last.png
```

## 3. Fazer a volta

Abra o modelo pronto **Wan2.2 14B FLF2V**, do mesmo guia. Ele cria o vídeo entre duas imagens. Use o mesmo tamanho, a mesma duração e a mesma descrição. A primeira imagem é a `last.png` e a última é a do passo 1. Salve como `part2.mp4`.

Por que duas partes? Com a mesma imagem nas duas pontas de um vídeo só, as cenas detalhadas saíam quase paradas.

## 4. Juntar as duas partes

Este comando põe uma parte depois da outra e mistura o fim com o começo, para o pulo não aparecer:

```powershell
& "C:\TURZX-V3.1.0-ENG\ffmpeg.exe" -i part1.mp4 -i part2.mp4 -filter_complex "[0:v][1:v]xfade=duration=0.2:offset=4.8,split[a][b];[a]trim=start=0.2,setpts=PTS-STARTPTS[body];[b]trim=end=0.2,setpts=PTS-STARTPTS[start];[body][start]xfade=duration=0.2:offset=9.4,format=yuv420p" -crf 12 loop.mp4
```

Os tempos são para duas partes de 81 quadros, a 16 quadros por segundo.

Solte o `loop.mp4` na página do montador. Ele gira e converte o vídeo para a tela sozinho.

## 5. Olhar o momento mais claro

É ali que os números ficam difíceis de ler. Se isso acontecer, ponha uma moldura mais escura embaixo deles.

## Movimento mais suave

Esta parte é opcional. Dentro do ComfyUI, também aumento os quadros de cada parte com o nó RIFE do [ComfyUI-Frame-Interpolation](https://github.com/Fannovel16/ComfyUI-Frame-Interpolation), em três vezes, e salvo a 48 quadros por segundo. A duração em segundos continua a mesma, então o comando do passo 4 não muda.

## As outras duas cenas

<details>
<summary><b>O dragão</b></summary>

![O dragão pronto](images/bone-dragon.webp)

Imagem, com seed 21:

```text
Ultra wide panoramic cinematic frame, dark fantasy, highly detailed 3D render. In the exact center a gigantic undead skeletal dragon with torn wings spread wide rises toward the camera, horned skull with burning red eyes, open jaws glowing crimson from inside. Behind it, a distant ruined gothic citadel on a cliff and rivers of red lava. The far left and far right are dark smoky valleys of black jagged rocks with faint red embers. Black sky with swirling smoke lit crimson, red and white color palette on black, dramatic rim light, deep shadows, epic scale.
```

Movimento:

```text
Static camera. The skeletal dragon beats its huge torn wings powerfully, swings its head and roars, crimson fire bursts from its jaws, the lava flows fast, smoke swirls and thousands of red embers fly upward across the whole scene. Continuous strong motion.
```

</details>

<details>
<summary><b>O kraken</b></summary>

![O kraken pronto](images/kraken.webp)

Imagem, com seed 11:

```text
Photorealistic cinematic 3D render, dark fantasy environment, macabre and epic, Unreal Engine 5 quality. Ultra wide panoramic frame with very deep perspective. A colossal kraken rises from a black stormy sea, its huge head with one glowing electric blue eye, giant tentacles with suckers curling high on both sides, crushing a small burning wooden ghost ship, electric blue lightning in the clouds, giant waves and spray. Strict palette: electric blue and cold white on black with a small amber fire. The main subject stands in the exact center of the picture. The far left and far right are calm, dark and smoky, almost black. Volumetric light, thick atmosphere, pure black shadows, high contrast, razor sharp details.
```

Movimento do primeiro vídeo. O raio se apaga:

```text
Static camera. The blue lightning goes out and the sky turns darker. The kraken heaves up and down in the raging sea, its giant tentacles whip and curl strongly, huge waves crash and splash, the ship rocks and burns, rain and spray fly across the whole scene.
```

Movimento do segundo vídeo. O raio cai de novo:

```text
Static camera. The kraken keeps heaving in the raging sea, its giant tentacles whip and curl strongly, huge waves crash and splash, the ship rocks and burns, then bright electric blue lightning strikes again from the clouds.
```

</details>

Mesmo com a mesma descrição e a mesma seed, a sua imagem pode sair um pouco diferente.
