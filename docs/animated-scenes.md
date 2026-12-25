# How I make the animated scenes

*[Leia em português](animated-scenes.pt-BR.md)*

This is how I made the reaper, the dragon and the kraken. Everything runs on my own PC, with free models. The page follows the reaper from start to finish, and the descriptions of the other two are at the end.

![The finished reaper, with the numbers on top](images/grim-reaper.webp)

## What I use

| Tool | What it does |
|---|---|
| Claude Code | writes the descriptions from my idea and runs everything below through a script of mine |
| [Pinokio](https://pinokio.co) | installs and opens ComfyUI |
| [ComfyUI](https://www.comfy.org/download) | runs the models |
| Z-Image-Turbo | draws the picture, in 8 steps |
| Wan 2.2 14B | makes the picture move, in 4 steps, with the lightx2v accelerator |
| RIFE | adds frames, so the movement looks smoother |
| ffmpeg | joins the videos. It comes with TURZX |

Before I spend time on a video, I look at the picture with the numbers on top. If something is hard to read, I change the picture first.

My script is not in this project. The steps below do the same thing by hand, on the screen of ComfyUI. To write the descriptions you can use any AI, or write them yourself.

## Before you start

**You need a graphics card with a lot of memory.** Mine has 16 GB. On it, each picture took about 20 seconds and each finished video about 3 minutes. The models also take many gigabytes of disk.

**No card like that?** Any service that turns a picture into a video works too. Ask for a static camera, download the video and drop it on the page of the builder. The scene may jump when it starts again, and that is all you lose. You can also use the three finished videos that come with the project.

**Install ComfyUI.** It is the free program that runs the models. You can get it from the [official site](https://www.comfy.org/download) or, as I did, from [Pinokio](https://pinokio.co), which installs it for you. The guides linked below say which model files to download and where to put them.

## 1. Draw the picture

In ComfyUI, open the template **Z-Image-Turbo** ([guide and models](https://docs.comfy.org/tutorials/image/z-image/z-image-turbo)). Set the size to **1920 x 480** and paste the description. This is the one of the reaper, with seed 13:

```text
Photorealistic cinematic 3D render, dark fantasy environment, macabre and epic, Unreal Engine 5 quality. Ultra wide panoramic frame with very deep perspective. A colossal grim reaper in a torn black hooded cloak towers over an endless field of tombstones, bright emerald green soul fire burning inside its skull and eyes, holding a gigantic curved scythe, streams of glowing green ghosts spiraling up from the graves toward its hand. Strict palette: emerald green and pale bone white on black. The main subject stands in the exact center of the picture. The far left and far right are calm, dark and smoky, almost black. Volumetric light, thick atmosphere, pure black shadows, high contrast, razor sharp details.
```

What I learned about descriptions:

- Ask for an "ultra wide panoramic frame", with the main subject in the center and dark, calm sides. The numbers go on the sides.
- Say only what you want to see. This model tends to ignore what you ask it to leave out.
- If the picture has lightning, it stays lit during the whole video. Ask for it in the movement instead, as in the kraken.

You can also start from a picture you already have. Cut it to 1920 x 480 first.

## 2. Make it move

Open the template **Wan2.2 14B I2V** ([guide and models](https://docs.comfy.org/tutorials/video/wan/wan2_2)). It turns a picture into a video. The same guide has a smaller 5B model for cards with 8 GB, which I did not try.

- Picture: the one from step 1
- Size: 1536 x 384
- Length: 81 frames, about 5 seconds

The movement of the reaper:

```text
Static camera. The grim reaper swings its gigantic scythe slowly from side to side, its torn cloak whips in the wind, streams of glowing green ghosts spiral fast around it, green soul fire blazes, thick fog flows between the tombstones.
```

Start with "Static camera." and ask for strong movement. What moves by itself works best: fire, smoke, water, snow, wings and cloth.

Save the video as `part1.mp4`. Then take its last frame. Open PowerShell in the folder of the video and run this, with the path of your TURZX:

```powershell
& "C:\TURZX-V3.1.0-ENG\ffmpeg.exe" -sseof -0.2 -i part1.mp4 -update 1 last.png
```

## 3. Make the way back

Open the template **Wan2.2 14B FLF2V**, from the same guide. It makes the video between two pictures. Use the same size, length and description. The first picture is `last.png` and the last one is the picture from step 1. Save it as `part2.mp4`.

Why two parts? With the same picture at both ends of a single video, detailed scenes came out almost still.

## 4. Join the two

This puts one part after the other and blends the end into the beginning, so the jump does not show:

```powershell
& "C:\TURZX-V3.1.0-ENG\ffmpeg.exe" -i part1.mp4 -i part2.mp4 -filter_complex "[0:v][1:v]xfade=duration=0.2:offset=4.8,split[a][b];[a]trim=start=0.2,setpts=PTS-STARTPTS[body];[b]trim=end=0.2,setpts=PTS-STARTPTS[start];[body][start]xfade=duration=0.2:offset=9.4,format=yuv420p" -crf 12 loop.mp4
```

The times are for two parts of 81 frames at 16 frames per second.

Drop `loop.mp4` on the page of the builder. It turns the video and converts it for the screen by itself.

## 5. Look at the brightest moment

That is where the numbers get hard to read. If they do, put a darker frame under them.

## Smoother movement

This part is optional. Inside ComfyUI, I also raise the frame rate of each part with the RIFE node of [ComfyUI-Frame-Interpolation](https://github.com/Fannovel16/ComfyUI-Frame-Interpolation), three times over, and save it at 48 frames per second. The length in seconds stays the same, so the command of step 4 does not change.

## The other two scenes

<details>
<summary><b>The dragon</b></summary>

![The finished dragon](images/bone-dragon.webp)

Picture, with seed 21:

```text
Ultra wide panoramic cinematic frame, dark fantasy, highly detailed 3D render. In the exact center a gigantic undead skeletal dragon with torn wings spread wide rises toward the camera, horned skull with burning red eyes, open jaws glowing crimson from inside. Behind it, a distant ruined gothic citadel on a cliff and rivers of red lava. The far left and far right are dark smoky valleys of black jagged rocks with faint red embers. Black sky with swirling smoke lit crimson, red and white color palette on black, dramatic rim light, deep shadows, epic scale.
```

Movement:

```text
Static camera. The skeletal dragon beats its huge torn wings powerfully, swings its head and roars, crimson fire bursts from its jaws, the lava flows fast, smoke swirls and thousands of red embers fly upward across the whole scene. Continuous strong motion.
```

</details>

<details>
<summary><b>The kraken</b></summary>

![The finished kraken](images/kraken.webp)

Picture, with seed 11:

```text
Photorealistic cinematic 3D render, dark fantasy environment, macabre and epic, Unreal Engine 5 quality. Ultra wide panoramic frame with very deep perspective. A colossal kraken rises from a black stormy sea, its huge head with one glowing electric blue eye, giant tentacles with suckers curling high on both sides, crushing a small burning wooden ghost ship, electric blue lightning in the clouds, giant waves and spray. Strict palette: electric blue and cold white on black with a small amber fire. The main subject stands in the exact center of the picture. The far left and far right are calm, dark and smoky, almost black. Volumetric light, thick atmosphere, pure black shadows, high contrast, razor sharp details.
```

Movement of the first video. The lightning goes out:

```text
Static camera. The blue lightning goes out and the sky turns darker. The kraken heaves up and down in the raging sea, its giant tentacles whip and curl strongly, huge waves crash and splash, the ship rocks and burns, rain and spray fly across the whole scene.
```

Movement of the second video. The lightning strikes again:

```text
Static camera. The kraken keeps heaving in the raging sea, its giant tentacles whip and curl strongly, huge waves crash and splash, the ship rocks and burns, then bright electric blue lightning strikes again from the clouds.
```

</details>

Even with the same description and seed, your picture may come out a little different.
