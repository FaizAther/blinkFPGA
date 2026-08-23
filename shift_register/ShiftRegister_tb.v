//------------------------------------------------------------------
//-- Testbench for ShiftRegister.v
//------------------------------------------------------------------
`default_nettype none
`timescale 100 ns / 10 ns

module ShiftRegister_tb ();

  reg CLK = 0;
  always #0.5 CLK = ~CLK;

  reg SW1 = 0;
  wire LED1, LED2, LED3, LED4;

  ShiftRegister UUT (
      .CLK (CLK),
      .SW1 (SW1),
      .LED1(LED1),
      .LED2(LED2),
      .LED3(LED3),
      .LED4(LED4)
  );

  task tick;
    begin
      @(posedge CLK);
      #1;   // let non-blocking updates settle
    end
  endtask

  task check_leds;
    input expected_led1;
    input expected_led2;
    input expected_led3;
    input expected_led4;
    input [255:0] msg;
    begin
      if (LED1 !== expected_led1 || LED2 !== expected_led2 ||
          LED3 !== expected_led3 || LED4 !== expected_led4)
        $fatal(1, "%s: LED=%b%b%b%b expected=%b%b%b%b",
               msg, LED4, LED3, LED2, LED1,
               expected_led4, expected_led3, expected_led2, expected_led1);
    end
  endtask

  initial begin
    $dumpvars(0, ShiftRegister_tb);

    // All zeros at start
    tick;
    tick;
    check_leds(0, 0, 0, 0, "initial");

    // Shift a 1 in (one cycle with SW1 high)
    SW1 = 1;
    tick;
    check_leds(1, 0, 0, 0, "after shift-in");

    // Shift zeros — bit walks LED1 -> LED2 -> LED3 -> LED4
    SW1 = 0;
    tick;
    check_leds(0, 1, 0, 0, "bit at LED2");

    tick;
    check_leds(0, 0, 1, 0, "bit at LED3");

    tick;
    check_leds(0, 0, 0, 1, "bit at LED4");

    tick;
    check_leds(0, 0, 0, 0, "bit shifted out");

    // Shift pattern 1011 in (LSB first: SW1 on each tick)
    SW1 = 1; tick;
    SW1 = 1; tick;
    SW1 = 0; tick;
    SW1 = 1; tick;
    check_leds(1, 0, 1, 1, "pattern loaded");

    $display("ShiftRegister_tb: all checks passed");
    $finish;
  end

endmodule
