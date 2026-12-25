# TURZX theme builder

Crie o seu próprio tema para a tela TURZX de 9,2" em poucos minutos. Escolha um exemplo ou comece com a tela vazia, solte a sua imagem ou vídeo em cima, escolha o que quer ver e clique em um botão. O tema aparece dentro do app oficial, pronto para usar.

*[Read it in English](README.md)*

![Tema com um ceifador, fantasmas verdes se mexendo e os números da CPU, da placa de vídeo e do FPS](docs/images/grim-reaper.webp)
![Tema com um dragão de ossos batendo as asas e uma linha de números embaixo](docs/images/bone-dragon.webp)
![Tema com um kraken na tempestade e gráficos dos dois lados](docs/images/kraken.webp)

*Três dos seis exemplos que vêm junto. Os números aqui são de amostra. Na sua tela são os de verdade.*

Este é um projeto não oficial, sem ligação com a TURZX. Foi testado em uma tela de 9,2", deitada, com o app TURZX V3.1.0 em inglês. A de 8,8" usa temas do mesmo tamanho, então pode funcionar nela também. Se você testar, abra uma issue e conte como foi. As telas menores da TURZX e as de outras marcas não funcionam com ele por enquanto.

## Por que eu fiz

Fiz para uso pessoal. Achei a ideia legal, porque dá para criar temas bem bonitos, e resolvi compartilhar.

Eu uso com o Claude Code: descrevo a ideia e ele monta o tema comigo. Mas você não precisa do Claude, nem de IA nenhuma. Tentei deixar pronto para cada um conectar o que quiser: o Codex, uma chave da OpenRouter, qualquer IA que crie imagens ou só uma foto sua.

## Abrir em três passos

Você precisa do Windows 10 ou 11 e do app oficial da TURZX já no seu PC. Não precisa instalar mais nada.

1. **Baixe.** Clique no botão verde **Code**, no alto desta página, e escolha **Download ZIP**.
2. **Extraia.** Clique com o botão direito no ZIP, escolha **Extrair Tudo** e use uma pasta comum, como Documentos.
3. **Abra.** Dê dois cliques em `start.cmd`. Uma janela preta abre e, em seguida, a página abre no seu navegador.

O Windows pode avisar que o arquivo veio da internet, porque o projeto não tem assinatura. Tudo aqui é texto, então dá para abrir os arquivos no Bloco de Notas e ler antes. Para continuar, clique em **Executar**, ou em **Mais informações** e depois em **Executar assim mesmo**.

Deixe a janela preta aberta enquanto usa a página. Quando terminar, feche. Se fechou a página sem querer, dê dois cliques em `start.cmd` de novo.

## Criar o primeiro tema

A página é em inglês, mas os sensores aparecem com o nome nas duas línguas.

![A página do montador, com a tela no alto, as molduras e linhas embaixo dela e os painéis](docs/images/editor.jpg)

1. **Escolha por onde começar.** Abra um dos seis exemplos, cada um com um layout diferente, ou clique em **Start from scratch** para começar do zero.
2. **Solte a sua imagem ou vídeo em cima da tela.** Serve qualquer tamanho. Ela preenche a tela, a sobra é cortada, e o controle **Position** escolhe qual parte fica.
3. **Arrume do seu jeito, se quiser.** Arraste as peças. A lista tem os 43 sensores do app, e a fileira embaixo da tela tem molduras e linhas. A bolinha amarela da peça selecionada muda o tamanho e, nas linhas, também a direção.
4. **Clique em Create theme.**
5. **Reabra o TURZX.** Saia dele pelo ícone perto do relógio do Windows, porque fechar a janela só esconde o app. Abra de novo, escolha o seu tema na lista **Themes** e clique em **Run**.

Mudou de ideia? O tema continua na página, em "Your themes". Lá dá para abrir de novo ou apagar, no botão **Delete**.

## Não tem imagem? Peça para uma IA

Esta parte é opcional. A página tem um campo para descrever a cena, em português mesmo, e três caminhos:

| Caminho | O que precisa | Quanto custa |
|---|---|---|
| Clicar em **Copy prompt** e colar no ChatGPT, no Gemini ou em outra IA que crie imagens | uma conta lá | o que essa IA cobrar |
| Clicar em **Create picture here** | uma chave da [OpenRouter](https://openrouter.ai) | US$ 0,01 por imagem no modelo que já vem escolhido (preço de dezembro de 2026) |
| Abrir esta pasta no Codex ou no Claude Code e pedir "faz um tema com um samurai na chuva" | um plano de um deles | conta no limite do seu plano |

O texto já pede o formato largo e as laterais mais escuras, onde ficam os números.

**Sobre a chave.** Na primeira vez que você clica em **Create picture here**, a página abre um arquivo de texto para você colar a chave. Ponha um limite de crédito baixo nela, lá na OpenRouter, e nunca mande o arquivo `.env` para ninguém, porque é nele que a chave fica. Toda imagem também fica guardada na pasta `pictures`, para usar de novo depois.

**Sobre o Codex e o Claude Code.** O arquivo `AGENTS.md` ensina a eles as medidas, as cores e os sensores. O Codex consegue [criar a imagem sozinho](https://learn.chatgpt.com/docs/image-generation), menos no plano grátis do ChatGPT. O Claude [não cria esse tipo de imagem](https://support.claude.com/en/articles/9002504-can-claude-generate-images): ele monta o tema, e a imagem vem de você ou da chave. Isso foi testado com o Claude e ainda não com o Codex.

## Como eu faço os vídeos

O ceifador, o dragão e o kraken lá de cima são vídeos prontos que vêm junto com o projeto. Abra na página e use como estão, ou troque o que vai em cima.

Eu faço tudo no meu próprio PC, com modelos de IA gratuitos:

1. Conto a ideia para o Claude Code, e ele escreve a descrição da cena.
2. O ComfyUI desenha a imagem com o modelo Z-Image-Turbo.
3. Olho a imagem com os números em cima e só continuo quando gosto.
4. O modelo Wan 2.2 transforma a imagem em um vídeo de cinco segundos. Depois faz um segundo vídeo, que volta para a primeira imagem.
5. O RIFE deixa o movimento mais suave, e um comando junta os dois vídeos. Assim a cena se repete sem dar um pulo.
6. O vídeo é girado e convertido para a tela. Aqui, o montador faz isso sozinho.

O [passo a passo](docs/animated-scenes.pt-BR.md) mostra como fazer cada parte e tem as descrições exatas que usei nas três cenas. Precisa de uma placa de vídeo boa. Se você não tem, a mesma página diz o que fazer.

## É seguro?

**A página só funciona no seu PC.** Ela recusa pedidos de outros sites, e suas imagens, vídeos e sensores não são enviados para lugar nenhum. O único botão que usa a internet é o **Create picture here**: ele manda a sua descrição e a sua chave para a OpenRouter, que repassa a descrição para a empresa do modelo de IA. Se você abrir esta pasta no Codex ou no Claude Code, o que eles lerem aqui vai para o serviço deles, como em qualquer outro projeto.

**Ele não mexe nos temas originais.** Na pasta do TURZX, só grava arquivos que começam com `tb-`. Quando substitui um arquivo dele mesmo, o antigo vai antes para a pasta `backup`. O **Delete** manda o tema para a Lixeira.

**Não tem programa escondido.** O projeto é feito de arquivos de texto, imagens e vídeos. Ele usa o PowerShell que já vem com o Windows e o `ffmpeg.exe` que já vem com o TURZX.

**Não abra arquivos `.turtheme` de outras pessoas**, nem os feitos aqui. Esse formato pode rodar código ao ser aberto ([a Microsoft explica](https://learn.microsoft.com/dotnet/standard/serialization/binaryformatter-security-guide)). Para trocar temas, faça como está na próxima parte.

## Compartilhar um tema

Cada tema que você cria é uma pasta dentro de `themes`, com a imagem, o vídeo e um `theme.json`. Mande essa pasta. A chave não vai junto, e o lugar onde um vídeo foi filmado é removido. Quem receber coloca na pasta `themes` do próprio PC, abre pela página e clica em **Create theme**.

Um tema só tem estes arquivos: `theme.json`, `background.png`, `background.mp4` e `preview.png`. Se o de outra pessoa tiver mais alguma coisa, apague o resto antes de usar.

## Quando algo dá errado

| O que acontece | O que fazer |
|---|---|
| A página pergunta onde está o TURZX ("Where is TURZX installed?") | Clique com o botão direito no ícone do TURZX, escolha **Abrir local do arquivo**, copie o endereço da pasta e cole na página |
| O tema novo não está na lista | O TURZX só enxerga temas novos quando abre. Saia pelo ícone perto do relógio e abra de novo |
| "Windows did not allow writing" | O TURZX está em `C:\Program Files`. Feche a janela preta, clique com o botão direito em `start.cmd` e escolha **Executar como administrador**. O seu tema vai estar esperando em "Your themes". Faça isso só com imagens, vídeos e temas em que você confia |
| "TURZX is using ... right now" | Escolha outro tema no TURZX, clique em **Run** e tente de novo |
| "The builder is not answering" | A janela preta foi fechada. Dê dois cliques em `start.cmd` de novo |
| O FPS não aparece | Ele precisa do RTSS aberto, que vem com o MSI Afterburner. A pasta do TURZX tem um guia chamado `FPS ON GUIDE` |
| A previsão do tempo está vazia | Ponha a sua cidade nas configurações do TURZX |
| Alguma coisa ficou cortada embaixo | O painel é um pouco mais baixo que o tema. Deixe os números entre as duas linhas finas que aparecem enquanto você arrasta |
| O vídeo ficou com a cor lavada | Isso pode acontecer com vídeo em HDR. Use um comum |

O vídeo fica sem som e é cortado em 30 segundos. `GPU memory free` e `SLC water pump` não se atualizaram no PC usado nos testes.

## Licença

O código está sob a [licença MIT](LICENSE): use, mude e compartilhe. Ele vem sem garantia, então o uso é por sua conta. As cenas dos exemplos foram feitas com IA e também são de uso livre.

TURZX é um nome do seu dono. Nada do app oficial está incluído aqui.
