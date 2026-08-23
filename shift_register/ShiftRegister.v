//------------------------------------------------------------------
//-- ShiftRegister — Go board project
//------------------------------------------------------------------
`default_nettype none

module ShiftRegister (
    input  CLK,   // 25 MHz
    input  SW1,
    output LED1,
    output LED2,
    output LED3,
    output LED4
);

  reg [3:0] r_ShiftRegister = 4'b0;
  assign LED1 = r_ShiftRegister[0];
  assign LED2 = r_ShiftRegister[1];
  assign LED3 = r_ShiftRegister[2];
  assign LED4 = r_ShiftRegister[3];

  always @(posedge CLK)
  begin
    r_ShiftRegister <= {r_ShiftRegister[2:0], SW1};
  end

endmodule
