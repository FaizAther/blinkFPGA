//------------------------------------------------------------------
//-- Multiplexer — Go board project
//------------------------------------------------------------------
`default_nettype none

module Multiplexer (
    input  CLK,   // 25 MHz
    input  SW1,
    input  SW2,
    input  SW3,
    input  SW4,
    output LED1,
    output LED2,
    output LED3,
    output LED4
);

  reg r_LED1 = 1'b0;
  reg r_LED2 = 1'b0;
  reg r_LED3 = 1'b0;
  reg r_LED4 = 1'b0;

  assign LED1 = r_LED1;
  assign LED2 = r_LED2;
  assign LED3 = r_LED3;
  assign LED4 = r_LED4;


  always @(posedge CLK)
  begin
    r_LED1 <= !SW1 & !SW2 ? SW3 : 1'b0;
    r_LED2 <= !SW1 & SW2 ? SW3 : 1'b0;
    r_LED3 <= SW1 & !SW2 ? SW3 : 1'b0;
    r_LED4 <= SW1 & SW2 ? SW3 : 1'b0;
  end
endmodule
