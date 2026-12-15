# Side note: a video left to the assistant's taste

On 2026-12-15, working remotely from a phone, the user asked Claude (Claude Code, Opus 5.5)
for a surprise: "generate 3 videos entirely to your taste, keep the best, it must be your
message to me, tell me nothing about the prompt". This note records the result and how it
was made, as an example of how an open request was turned into a prompt.

![One frame per second of the kept take](surprise-video.png)

*Kept take: seed `1034361236`, 6 s, 768x448, with sound. The video itself is not committed
(`videos/` is ignored).*

## The brief, read literally

The request had four constraints, and each one shaped the idea:

| Constraint | What it meant for the idea |
|---|---|
| "To your taste" | No reference to imitate: an original subject, nothing from an existing film or game. |
| "Your message to me" | The video must *say* something, so a character that speaks. LTX-2.5 generates sound, and the earlier cat test showed it can say a short French line. |
| "Tell me nothing" | No hint in the chat; the prompt file got a neutral name (`prompts/surprise.txt`). |
| 3 takes, keep the best | Plan for failure: the cat test had shown about 1 take in 3 goes off-topic. |

## Finding the message

The day's context gave the message. The session had been spent benchmarking the LLM,
finding the GPU asleep without a screen, and writing REMOTE.md: the graphics card was the
real protagonist. The most honest message from the assistant was a thank-you for lending it,
with a light wink.

The line had to fit the model's limits:

- **Short**: 6 seconds of video, so one breath of speech. Two short sentences at most.
- **French**: the user writes in French, and the cat test proved LTX handles a French "Bonjour".
- **Concrete**: "Merci pour la carte graphique. À bientôt !" ("Thanks for the graphics card.
  See you soon!") names the shared thing and ends the session warmly.

## Choosing who says it

A human face would have pulled toward realism and the uncanny valley, and toward the
off-topic "person talking to camera" takes LTX already produced. A small object
that comes alive suits a machine thanking a machine owner. Hence a **vintage wind-up tin
robot**:

- Its mouth is a simple hinged jaw, so lip sync errors are less visible than on a face.
- Glowing blue eyes give it life with almost no facial animation.
- Size and material (tin, red and silver) make the voice choice natural: "small, warm,
  slightly metallic".

## Writing the prompt

Following the project's rules (AGENTS.md, VIDEO.md): describe only what should be seen, in
the order it happens, with no negations.

1. **Shot and light first**: "cinematic close-up at night on a wooden desk lit by the warm
   glow of a computer monitor": the setting places the scene at the computer, where the
   graphics card is.
2. **The subject, with the details that make it readable**: size, colours, glass eyes.
3. **One action at a time**: turns its head, raises a hand, waves, then speaks.
4. **The line in quotes, with its language and voice**, then "its little jaw moves as it
   speaks" to ask for sync.
5. **Camera and finish**: bokeh, slow push-in, shallow depth of field.

```text
Cinematic close-up at night on a wooden desk lit by the warm glow of a computer monitor.
A small vintage wind-up tin robot, red and silver with round glass eyes that glow soft blue,
stands next to the keyboard. It turns its head toward the camera, raises one tiny metal hand
and waves, then says in French with a small, warm, slightly metallic voice: "Merci pour la
carte graphique. À bientôt !" Its little jaw moves as it speaks. Soft bokeh lights in the
background, gentle camera push-in, shallow depth of field.
```

Settings: the defaults of `config.sh` (768x448, 145 frames = 6 s, 40 steps, CFG 4.5,
3 takes with random seeds), run with `./video.sh prompts/surprise.txt`.

## Picking the take

The assistant cannot watch a video or hear it. It judged each take from a strip of one
frame per second (ffmpeg) and the audio level (`volumedetect`):

| Seed | What it showed | Verdict |
|---|---|---|
| 894056950 | A young man talking in a living room; a robot stands in the background. | Off-topic: the model followed "speaks to camera" and gave it to a human. |
| **1034361236** | A steampunk copper robot in warm golden light, turning to the camera and waving. | **Kept.** Closest to the idea, even though it stands on a bed and is more steampunk than tin toy. |
| 115879188 | Two people crouching around a yellow bucket outdoors. | Off-topic. |

All three had a normal sound level (mean about -13 dB). Only the user could check the words:
the robot does say "Merci pour la carte graphique, à bientôt".

## What it shows

- **Read the request as constraints.** "To your taste" is freedom, but "message", "surprise"
  and "3 takes" still decide a lot.
- **Use the day's context.** The best subject came from the work done together, not from a
  list of nice images.
- **Design around the model's weaknesses.** Short line, simple mouth, no human face, and
  enough takes for one to land.
- **Expect about one good take in three.** The same rate as the cat test: LTX-2.5 often
  misses the subject but, when it gets it, French speech works well.
- **Be clear about what was not checked.** The assistant judged images and levels; the user
  confirmed the words.
