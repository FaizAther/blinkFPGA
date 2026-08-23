//------------------------------------------------------------------
//-- Blinking LED
//------------------------------------------------------------------

module Test (
    input  CLK,   // 25MHz clock
    input  SW1,   //-- Switch 1
    input  SW2,   //-- Switch 2
    input  SW4,   //-- Switch 4
    output LED1,  //-- LED to Blink
    //-- The other LEDs
    output LED2,
    output LED3,
    output LED4
);

  reg [32:0] counter = 0;

  always @(posedge CLK) counter <= counter + 1;

  assign LED1 = ~(SW1 & SW2);
  assign LED2 = ~LED1 &counter[24];
  assign LED3 = counter[25];
  // assign LED4 = counter[26];

  reg r_LED4 = 1'b0;
  reg r_LED4_state = 1'b0;
  assign LED4 = r_LED4_state;
  always @(posedge CLK, SW4)
  begin
    if (SW4)
    begin
      r_LED4 <= 1'b1;
    end
    if (~SW4 & r_LED4)
    begin
      r_LED4 <= 1'b0;
      r_LED4_state <= ~r_LED4_state;
    end
  end

  //-- Turn off the other LEDs
  // assign {LED2, LED3, LED4} = 3'b0;

endmodule

