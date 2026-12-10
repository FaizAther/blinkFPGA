//------------------------------------------------------------------
//-- FsmTurnLight — Go board project
//------------------------------------------------------------------
`default_nettype none

`include "../debounced_switch/DebouncedSwitch.v"

module one_sec_pulse (
  input CLK, // 25MHz
  input rst,
  output reg clk_en
);
  localparam CLK_FREQ = 25_000_000;
  reg [24:0] count = 0; // log(2, 25M)

  always @(posedge CLK)
  begin
    if (rst)
    begin
      count <= 25'd0;
      clk_en <= 1'b0;
    end
    else if (count == (CLK_FREQ - 1))
    begin
      count <= 25'd0;
      clk_en <= 1'b1;
    end
    else
    begin
      count <= count + 1;
      clk_en <= 1'b0;
    end
  end

endmodule

module QuadLight (
  input clk,
  input [3:0] val,
  output LED1,
  output LED2,
  output LED3,
  output LED4
);

  assign LED1 = val[0];
  assign LED2 = val[1];
  assign LED3 = val[2];
  assign LED4 = val[3];
endmodule

module FsmTurnLight (
    input  CLK,   // 25 MHz
    input  SW1,
  output LED1,
  output LED2,
  output LED3,
  output LED4,
);
  wire rst = 0;
  wire one_sec_clk;
  reg tick = 1'b0;
  reg [3:0] state;
  reg [3:0] val;
  reg [1:0] invert = 0;
  wire w_SW1;

localparam [3:0]
  P1 = 4'b0001,
  P2 = 4'b0011,
  P3 = 4'b0111,
  P4 = 4'b1111,
  POFF = 4'b0000;

  // Instantiate the debounced switch module
  DebouncedSwitch debounced_switch_inst (
    .CLK(CLK),
    .SW(SW1),
    .d_SW(w_SW1)
  );

  always @(posedge CLK)
  begin
    if (w_SW1)
    begin
      invert <= ~invert;
    end
  end

  one_sec_pulse osp (.CLK(CLK), .rst(rst), .clk_en(one_sec_clk));
  QuadLight ql (.clk(osp), .val(val), .LED1(LED1), .LED2(LED2), .LED3(LED3), .LED4(LED4));
  always @(posedge one_sec_clk)
  begin
    if (state == 2'b00)
    begin
      val <= invert ? {P1[0], P1[1], P1[2], P1[3]} : P1;
    end
    else if (state == 2'b01)
    begin
      val <= invert ? {P2[0], P2[1], P2[2], P2[3]} : P2;
    end
    else if (state == 2'b10)
    begin
      val <= invert ? {P3[0], P3[1], P3[2], P3[3]} : P3;
    end
    else if (state == 2'b11)
    begin
      val <= invert ? {P4[0], P4[1], P4[2], P4[3]} : P4;
    end
    state <= state + 1;
    if (state == 3'b100)
    begin
      state <= 0;
      val <= 4'b0;
    end
  end

endmodule
