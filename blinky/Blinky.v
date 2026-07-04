//------------------------------------------------------------------
//-- Blinking LED
//------------------------------------------------------------------

module Test (
    input  CLK,   // 25MHz clock
    input  SW1,   //-- Switch 1
    input  SW2,   //-- Switch 2
    output LED1,  //-- LED to Blink
    //-- The other LEDs
    output LED2,
    output LED3,
    output LED4
);

  reg [32:0] counter = 0;

  always @(posedge CLK) counter <= counter + 1;

  assign LED1 = ~(SW1 & SW2);
  assign LED2 = counter[24];
  assign LED3 = counter[25];
  assign LED4 = counter[26];  

  //-- Turn off the other LEDs
  // assign {LED2, LED3, LED4} = 3'b0;

endmodule

