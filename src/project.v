/*
 * Copyright (c) 2024 Renaldas Zioma
 * based on the VGA examples by Uri Shaked
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_ZachWByte_rainbow_parallax(
  input  wire [7:0] ui_in,    // Dedicated inputs
  output wire [7:0] uo_out,   // Dedicated outputs
  input  wire [7:0] uio_in,   // IOs: Input path
  output wire [7:0] uio_out,  // IOs: Output path
  output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
  input  wire       ena,      // always 1 when the design is powered, so you can ignore it
  input  wire       clk,      // clock
  input  wire       rst_n     // reset_n - low to reset
);

  // VGA signals (declared first, so they exist before we use them)
  wire hsync;
  wire vsync;
  wire [1:0] R;
  wire [1:0] G;
  wire [1:0] B;
  wire video_active;
  wire [9:0] pix_x;
  wire [9:0] pix_y;

  hvsync_generator hvsync_gen(
    .clk(clk),
    .reset(~rst_n),
    .hsync(hsync),
    .vsync(vsync),
    .display_on(video_active),
    .hpos(pix_x),
    .vpos(pix_y)
  );

  // NEW: two switches control the animation
  wire pause    = ui_in[7];   // button 7
  wire backward = ui_in[6];   // button 6

  // counter changes once per frame (vsync happens once per frame)
  reg [9:0] counter;
  always @(posedge vsync, negedge rst_n) begin
    if (~rst_n) begin
      counter <= 0;
    end else if (!pause) begin             // NEW: freeze when paused
      if (backward)
        counter <= counter - 1;            // NEW: run backwards
      else
        counter <= counter + 1;
    end
  end

  // animate layers
  wire [9:0] layer_a_x = pix_x - counter*16;   // NEW: "-" makes layer a move the other way
  wire [9:0] layer_a_y = pix_y + counter*2;

  wire [9:0] layer_b_x = pix_x + counter*7;
  wire [9:0] layer_b_y = pix_y + counter + counter/2;

  wire [9:0] layer_c_x = pix_x + counter*4;
  wire [9:0] layer_c_y = pix_y + counter/2;

  wire [9:0] layer_d_x = pix_x + counter*2;
  wire [9:0] layer_d_y = pix_y + counter/4;

  wire [9:0] layer_e_x = pix_x + counter/2;
  wire [9:0] layer_e_y = pix_y + counter/6;

  //                    checker shape          * transparency using pixel dithering
  wire layer_a = (layer_a_x[8] ^ layer_a_y[8]) & ( pix_y[1] ^ pix_x[0]);
  wire layer_b = (layer_b_x[7] ^ layer_b_y[7]) & (~pix_y[0] ^ pix_x[1]);
  wire layer_c =  layer_c_x[6] ^ layer_c_y[6] ;
  wire layer_d =  layer_d_x[5] ^ layer_d_y[5] ;
  wire layer_e = (layer_e_x[4] ^ layer_e_y[4]) & ( pix_y[1] ^ pix_x[0]);

  // ---------------- RAINBOW ----------------
  // 8 rainbow colours, written as {R, G, B} with 2 bits each (00 = off, 11 = full)
  function [5:0] rainbow;
    input [2:0] hue;
    case (hue)
      3'd0: rainbow = 6'b11_00_00;  // red
      3'd1: rainbow = 6'b11_01_00;  // orange
      3'd2: rainbow = 6'b11_11_00;  // yellow
      3'd3: rainbow = 6'b01_11_00;  // lime
      3'd4: rainbow = 6'b00_11_01;  // green
      3'd5: rainbow = 6'b00_11_11;  // cyan
      3'd6: rainbow = 6'b00_01_11;  // blue
      3'd7: rainbow = 6'b10_00_11;  // purple
    endcase
  endfunction

  // which rainbow colour each layer shows: diagonal bands that move with the layer,
  // plus counter[5:3] so the colours also slowly cycle over time
  wire [9:0] diag_a = layer_a_x + layer_a_y;
  wire [9:0] diag_b = layer_b_x + layer_b_y;
  wire [9:0] diag_c = layer_c_x + layer_c_y;
  wire [9:0] diag_d = layer_d_x + layer_d_y;

  wire [2:0] hue_a = diag_a[8:6] + counter[5:3];
  wire [2:0] hue_b = diag_b[7:5] + counter[5:3] + 3'd3;   // offset so b looks different from a
  wire [2:0] hue_c = diag_c[6:4] + counter[5:3];
  wire [2:0] hue_d = diag_d[5:3] + counter[5:3];

  wire [5:0] color_a  = rainbow(hue_a);                           // closest layer: full brightness
  wire [5:0] color_b  = rainbow(hue_b);
  wire [5:0] color_c  = rainbow(hue_c) & 6'b10_10_10;             // a bit darker
  wire [5:0] color_de = (rainbow(hue_d) & 6'b10_10_10) >> 1;      // farthest layers: dim

  assign {R, G, B} =
      video_active ?
        (layer_a ? color_a :
          (layer_b ? color_b :
            (layer_c ? color_c :
              (layer_d ? color_de :
                (layer_e ? color_de : 6'b00_00_00))))) : 6'b00_00_00;

  // TinyVGA PMOD
  assign uo_out = {hsync, B[0], G[0], R[0], vsync, B[1], G[1], R[1]};

  // Unused outputs assigned to 0.
  assign uio_out = 0;
  assign uio_oe  = 0;

  // Suppress unused signals warning
  wire _unused_ok = &{ena, uio_in, ui_in[5:0], diag_a[9], diag_b[9:8], diag_c[9:7], diag_d[9:6]};

endmodule
