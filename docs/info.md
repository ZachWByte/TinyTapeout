<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

The design generates a 640x480 @ 60 Hz VGA signal (25.175 MHz pixel clock) using `hvsync_generator`, which provides
the horizontal/vertical sync pulses and the current pixel position.

Five checkerboard "layers" of different square sizes are drawn on top of each other. A 10-bit counter increments once
per frame (on vsync), and each layer is scrolled by a different multiple of this counter, so the larger (closer) layers
move faster than the smaller (farther) ones, creating a parallax effect. Some layers use pixel dithering to look
semi-transparent.

Each layer is coloured from an 8-colour rainbow palette. The colour is chosen by diagonal bands that move with the
layer, plus a slow time-based offset so the colours cycle. Closer layers are drawn at full brightness and farther
layers are dimmed.

The output uses the TinyVGA PMOD pinout (2 bits per colour channel).

## How to test

Connect a TinyVGA PMOD to the output pins and a VGA monitor to the PMOD. Provide a 25.175 MHz clock (25 MHz also works
on most monitors) and release reset. The animation should start immediately.

- `ui[7]` (Pause): hold high to freeze the animation.
- `ui[6]` (Reverse): hold high to run the animation backwards.

## External hardware

- [TinyVGA PMOD](https://github.com/mole99/tiny-vga)
- VGA monitor
