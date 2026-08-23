//------------------------------------------------------------------
//-- LinearFeedbackShiftRegister — Go board project
//------------------------------------------------------------------
`default_nettype none

module LinearFeedbackShiftRegister (
    input  CLK,   // 25 MHz
    input  SW1,
    output LED1,
    output LED2,
    output LED3
);

  reg [2:0] r_ShiftRegister = 3'b000;

  // 25 MHz clock -> 25_000_000 cycles = 1 second
  parameter c_CLKS_PER_SEC = 25000000;
  reg [24:0] r_count = 0;

  assign LED1 = r_ShiftRegister[0];
  assign LED2 = r_ShiftRegister[1];
  assign LED3 = r_ShiftRegister[2];

  // reg w_XNOR = r_ShiftRegister[2] ~^ r_ShiftRegister[1];

  always @(posedge CLK)
  begin
    if (r_count == c_CLKS_PER_SEC - 1) // add delay to see the leds patterns as per book page 100
    begin
      r_count <= 0;
      r_ShiftRegister <= {
                          r_ShiftRegister[1], // -> bit2 msb
                          r_ShiftRegister[0], // bit 1
                          ~(r_ShiftRegister[2] ^ r_ShiftRegister[1]) // bit 0
                        };
      // r_ShiftRegister <= {r_ShiftRegister[1:0], w_XNOR};
    end
    else
      r_count <= r_count + 1;
  end

endmodule
