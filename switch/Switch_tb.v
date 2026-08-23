//------------------------------------------------------------------
//-- Testbench for Switch.v (Go board)
//------------------------------------------------------------------
`default_nettype none
`timescale 100 ns / 10 ns

module Switch_tb ();

  // 100 ns clock period (10 MHz sim clock)
  reg CLK = 0;
  always #0.5 CLK = ~CLK;

  reg SW1 = 0;
  reg SW2 = 0;
  reg SW4 = 0;

  wire LED1;

  Test UUT (
      .CLK (CLK),
      .SW1 (SW1),
      .SW2 (SW2),
      .SW4 (SW4),
      .LED1(LED1)
  );

  initial begin
    $dumpvars(0, Switch_tb);

    // r_LED1 starts at 0
    repeat (4) @(posedge CLK);
    if (LED1 !== 1'b0)
      $fatal(1, "LED1 should start off");

    // SW1 press (0 -> 1) toggles LED1 on
    SW1 = 1;
    repeat (2) @(posedge CLK);
    $display("after press: LED1=%b", LED1);
    if (LED1 !== 1'b1)
      $fatal(1, "LED1 should toggle on after SW1 press");

    // SW1 held high — no extra toggle
    repeat (4) @(posedge CLK);
    if (LED1 !== 1'b1)
      $fatal(1, "LED1 should not toggle while SW1 held");

    // SW1 release — no toggle
    SW1 = 0;
    repeat (4) @(posedge CLK);
    if (LED1 !== 1'b1)
      $fatal(1, "LED1 should not toggle on SW1 release");

    // second press toggles LED1 off
    SW1 = 1;
    repeat (2) @(posedge CLK);
    SW1 = 0;
    repeat (2) @(posedge CLK);
    $display("after second press: LED1=%b", LED1);
    if (LED1 !== 1'b0)
      $fatal(1, "LED1 should toggle off on second SW1 press");

    // third press toggles LED1 on again
    SW1 = 1;
    repeat (2) @(posedge CLK);
    SW1 = 0;
    repeat (2) @(posedge CLK);
    if (LED1 !== 1'b1)
      $fatal(1, "LED1 should toggle on again on third press");

    $display("Switch_tb: all checks passed");
    $finish;
  end

endmodule
