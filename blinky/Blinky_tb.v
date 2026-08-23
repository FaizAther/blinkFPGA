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

  // 100 ns clock (10 MHz in simulation — faster than the real 25 MHz)
  reg CLK = 0;
  always #0.5 CLK = ~CLK; // 50% duty cycle
// Delay:     0.5 × 100 ns = 50 ns per toggle
// Half period: 50 ns
// Full period: 50 ns + 50 ns = 100 ns
// Frequency:   1 / 100 ns = 10 MHz

// CLK  ___/‾‾‾\___/‾‾‾\___
//      |<-50ns-->|
//      |<--- 100 ns ---->|  = one cycle

  reg SW1 = 0;
  reg SW2 = 0;
  reg SW4 = 0;

  wire LED1, LED2, LED3, LED4;

  Test UUT (
      .CLK (CLK),
      .SW1 (SW1),
      .SW2 (SW2),
      .SW4 (SW4),
      .LED1(LED1),
      .LED2(LED2),
      .LED3(LED3),
      .LED4(LED4)
  );

  initial begin
    $dumpvars(0, Blinky_tb);

    // LED1 is active-low when both switches are pressed
    SW1 = 0;
    SW2 = 0;
    #1;
    if (LED1 !== 1'b1)
      $fatal(1, "LED1 should be on when switches are open");

    SW1 = 1;
    SW2 = 1;
    #1;
    if (LED1 !== 1'b0)
      $fatal(1, "LED1 should be off when SW1 and SW2 are pressed");

    SW1 = 0;
    SW2 = 0;

    // SW4: press then release toggles LED4
    repeat (2) @(posedge CLK);
    SW4 = 1;
    repeat (4) @(posedge CLK);
    SW4 = 0;
    repeat (4) @(posedge CLK);
    if (LED4 !== 1'b1)
      $fatal(1, "LED4 should toggle high after SW4 press/release");

    SW4 = 1;
    repeat (4) @(posedge CLK);
    SW4 = 0;
    repeat (4) @(posedge CLK);
    if (LED4 !== 1'b0)
      $fatal(1, "LED4 should toggle low on second SW4 press/release");

    // Run long enough to see counter-driven LEDs change in GTKWave
    repeat (1_000_000) @(posedge CLK);

    $display("Blinky_tb: all checks passed");
    $finish;
  end

endmodule
