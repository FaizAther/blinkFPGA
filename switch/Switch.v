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


  reg r_LED1 = 1'b0;
  reg r_SW1 = 1'b0;
  assign LED1 = r_LED1;

  always @(posedge CLK)
  begin
    r_SW1 <= SW1; // create a register to store the state of the switch
    if (r_SW1 == 1'b0 && SW1 == 1'b1) r_LED1 <= ~r_LED1; // toggle the LED when the switch is pressed
  end

endmodule
