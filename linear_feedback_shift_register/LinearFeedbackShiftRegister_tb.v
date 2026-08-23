//------------------------------------------------------------------
//-- Testbench for LinearFeedbackShiftRegister.v
//------------------------------------------------------------------
`default_nettype none
`timescale 100 ns / 10 ns

module LinearFeedbackShiftRegister_tb ();

  reg CLK = 0;
  always #0.5 CLK = ~CLK;

  reg SW1 = 0;
  wire LED1;

  LinearFeedbackShiftRegister UUT (
      .CLK (CLK),
      .SW1 (SW1),
      .LED1(LED1)
  );

  initial begin
    $dumpvars(0, LinearFeedbackShiftRegister_tb);

    SW1 = 0;
    repeat (4) @(posedge CLK);
    if (LED1 !== 1'b0)
      $fatal(1, "LED1 should be off when SW1 is off");

    SW1 = 1;
    repeat (4) @(posedge CLK);
    if (LED1 !== 1'b1)
      $fatal(1, "LED1 should be on when SW1 is on");

    $display("LinearFeedbackShiftRegister_tb: all checks passed");
    $finish;
  end

endmodule
