# TURZX theme builder

Make your own theme for the TURZX 9.2" screen in a few minutes. Pick an example or start from an empty screen, drop your picture or video on it, choose what you want to see and press one button. The theme shows up inside the official app, ready to use.

*[Leia em português](README.pt-BR.md)*

![Theme with a grim reaper, green ghosts moving and the CPU, GPU and FPS numbers](docs/images/grim-reaper.webp)
![Theme with a skeletal dragon beating its wings and one line of numbers at the bottom](docs/images/bone-dragon.webp)
![Theme with a kraken in a storm and history charts on both sides](docs/images/kraken.webp)

*Three of the six examples that come with it. The numbers here are samples. On your screen they are the real ones.*

This is an unofficial project, with no connection to TURZX. It was tested on one 9.2" screen, in landscape, with the TURZX V3.1.0 app in English. The 8.8" uses themes of the same size, so it may work there too. If you try it, open an issue and say how it went. The smaller TURZX screens and other brands do not work with it for now.

## Why I made it

I made this for my own use. I liked the idea, because you can make some really nice themes with it, so I decided to share it.

I use it with Claude Code: I describe the idea and it builds the theme with me. You do not need Claude, or any AI at all. I tried to leave it ready for you to connect whatever you like: Codex, an OpenRouter key, any AI that makes pictures, or just a photo of your own.

## Open it in three steps

You need Windows 10 or 11 and the official TURZX app already on your PC. There is nothing else to install.

1. **Download.** Press the green **Code** button at the top of this page and choose **Download ZIP**.
2. **Extract.** Right-click the ZIP, choose **Extract All** and pick a normal folder, such as Documents.
3. **Open.** Double-click `start.cmd`. A black window opens and then the page opens in your browser.

Windows may warn you about a file from the internet, because this project is not signed. Everything here is plain text, so you can open the files in Notepad and read them first. To go on, press **Run**, or **More info** and then **Run anyway**.

Keep the black window open while you use the page. When you are done, close it. If you closed the page by mistake, double-click `start.cmd` again.

## Make your first theme

![The page of the builder, with the screen on top, the frames and lines under it and the panels below](docs/images/editor.jpg)

1. **Pick a start.** Open one of the six examples, each with a different layout, or press **Start from scratch**.
2. **Drop your picture or video on the screen.** Any size works. It fills the screen, the extra is cut off, and the Position slider picks which part stays.
3. **Arrange it, if you want.** Drag things around. The list has the 43 sensors of the app, with names in English and Portuguese, and the strip under the screen has frames and lines. The yellow dot on the selected piece changes its size, and on a line it also changes the direction.
4. **Press Create theme.**
5. **Restart TURZX.** Quit it from its icon near the Windows clock, because closing the window only hides it. Open it again, pick your theme in the **Themes** list and press **Run**.

Changed your mind? Your theme stays under "Your themes" on the page, where you can open it again or delete it.

## No picture? Ask an AI

This part is optional. The page has a box where you describe the scene, and three ways to go from there:

| Way | What you need | What it costs |
|---|---|---|
| **Copy prompt** and paste it in ChatGPT, Gemini or another AI that makes pictures | an account there | whatever that AI charges |
| **Create picture here** | an [OpenRouter](https://openrouter.ai) key | US$ 0.01 per picture with the model that comes chosen (price of December 2026) |
| Open this folder in Codex or Claude Code and ask "make me a theme with a samurai in the rain" | a plan with one of them | it counts against the limits of your plan |

The prompt already asks for the wide shape and for darker sides, where the numbers go.

**About the key.** The first time you press **Create picture here**, the page opens a text file where you paste it. Set a small credit limit on the key in OpenRouter, and never send the `.env` file to anyone, because that is where the key is kept. Every picture is also saved in the `pictures` folder, so you can use it again.

**About Codex and Claude Code.** The `AGENTS.md` file teaches them the sizes, the colors and the sensors. Codex can [make the picture itself](https://learn.chatgpt.com/docs/image-generation), except on the free ChatGPT plan. Claude [does not make this kind of picture](https://support.claude.com/en/articles/9002504-can-claude-generate-images): it arranges the theme, and the picture comes from you or from the key. This was tried with Claude, not yet with Codex.

## How I make the videos

The reaper, the dragon and the kraken above are finished videos that come with the project. Open them on the page and use them as they are, or change what is on top.

I make them on my own PC, with free AI models:

1. I tell Claude Code the idea, and it writes the description of the scene.
2. ComfyUI draws the picture with the Z-Image-Turbo model.
3. I look at the picture with the numbers on top, and only go on when I like it.
4. The Wan 2.2 model turns the picture into a video of five seconds. Then it makes a second video, which goes back to the first picture.
5. RIFE makes the movement smoother, and one command joins the two videos, so the scene repeats without a jump.
6. The video is turned and converted for the screen. Here, the builder does that by itself.

The [step by step](docs/animated-scenes.md) shows how to do each part and has the exact descriptions I used in the three scenes. It needs a good graphics card. If you do not have one, the same page tells you what to do.

## Is it safe?

**The page works only on your PC.** It refuses requests from other sites, and your pictures, videos and sensors are not sent anywhere. The only button that uses the internet is **Create picture here**: it sends your description and your key to OpenRouter, which passes the description on to the company of the AI model. If you open this folder in Codex or Claude Code, what they read here goes to their service, as in any other project.

**It does not touch the original themes.** In the TURZX folder it only writes files that start with `tb-`. When it replaces one of its own files, the old one goes to the `backup` folder here first. **Delete** sends the theme to the Recycle Bin.

**There is no program hidden in it.** The project is made of text files, pictures and videos. It uses the PowerShell that comes with Windows and the `ffmpeg.exe` that comes with TURZX.

**Do not open `.turtheme` files from other people**, not even the ones made here. That format can run code when it is opened ([Microsoft explains why](https://learn.microsoft.com/dotnet/standard/serialization/binaryformatter-security-guide)). To exchange themes, do it as explained in the next part.

## Sharing a theme

Each theme you make is a folder inside `themes`, with the picture, the video and a `theme.json`. Send that folder. The key is not in it, and the place where a video was filmed is removed. Whoever receives it puts it in their own `themes` folder, opens it on the page and presses **Create theme**.

A theme only has these files: `theme.json`, `background.png`, `background.mp4` and `preview.png`. If one from someone else has anything more, delete the rest before you use it.

## When something goes wrong

| What happens | What to do |
|---|---|
| The page asks where TURZX is | Right-click the TURZX icon, choose **Open file location**, copy the address of that folder and paste it on the page |
| The new theme is not in the list | TURZX only sees new themes when it starts. Quit it from its icon near the clock and open it again |
| "Windows did not allow writing" | TURZX is in `C:\Program Files`. Close the black window, right-click `start.cmd` and choose **Run as administrator**. Your theme will be waiting under "Your themes". Do this only with pictures, videos and themes you trust |
| "TURZX is using ... right now" | Pick another theme in TURZX, press **Run** and try again |
| "The builder is not answering" | The black window was closed. Double-click `start.cmd` again |
| FPS does not show | It needs RTSS running, which comes with MSI Afterburner. The TURZX folder has a guide called `FPS ON GUIDE` |
| Weather is empty | Set your city in the settings of TURZX |
| Something is cut at the bottom | The panel is a little shorter than the theme. Keep the numbers between the two thin lines that show up while you drag |
| The video lost its colors | HDR videos may look washed out. Use a normal one |

Videos lose their sound and are cut at 30 seconds. `GPU memory free` and `SLC water pump` did not update on the PC used for testing.

## License

The code is under the [MIT license](LICENSE): use it, change it and share it. It comes with no warranty, so you use it at your own risk. The scenes of the examples were made with AI and are free to use as well.

TURZX is a name of its owner. Nothing from the official app is included here.
