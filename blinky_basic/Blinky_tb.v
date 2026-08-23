//------------------------------------------------------------------
//-- Testbench for Blinky.v (Go board)
//------------------------------------------------------------------
`default_nettype none
`timescale 100 ns / 10 ns // each division is 10ns long
//         ^^^^^^  ^^^^^
//       time unit / precision

// 100 ns (time unit) | Every # delay is counted in 100 ns steps
// 10 ns (precision)  | Smallest timestep the simulator can represent

module Blinky_tb ();

  reg SW1;
  reg SW2;
  // reg SW4 = 0;

  wire LED1;
  // , LED2, LED3, LED4;

  Test UUT (
      .SW1 (SW1),
      .SW2 (SW2),
      .LED1(LED1)
  );
  // .CLK (CLK),
  // .SW4 (SW4),
  // .LED2(LED2),
  // .LED3(LED3),
  // .LED4(LED4)

  initial begin
    $dumpvars(0, Blinky_tb);

    // LED1 is active-low when both switches are pressed
    SW1 = 0;
    SW2 = 0;
    #10;
    if (LED1 !== 1'b0)
      $fatal(1, "LED1 should be off when switches are off");

    SW1 = 0;
    SW2 = 1;
    #10;
    if (LED1 !== 1'b0)
      $fatal(1, "LED1 should be on when SW2 is on");

    SW1 = 1;
    SW2 = 1;
    #10;
    if (LED1 !== 1'b0)
      $fatal(1, "LED1 should be on when SW1 and SW2 are on");
    
    SW1 = 1;
    SW2 = 1;
    #10;
    $display("Blinky_tb: LED1: %b", LED1);
    if (LED1 !== 1'b1)
    begin
      $fatal(1, "LED1 should be on when SW1 and SW2 are pressed");
    end

    $display("Blinky_tb: all checks passed");
    $finish;
  end

endmodule
