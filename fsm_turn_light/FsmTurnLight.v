//------------------------------------------------------------------
//-- FsmTurnLight — Lab 4–style FSM (Go board, 4 LEDs)
//-- Ports: CLK, SW1=left, SW2=right, SW3=reset, LED1..LED4
//-- Older draft saved as FsmTurnLight_sol.v.bak (not synthesized)
//------------------------------------------------------------------
`default_nettype none

`include "../debounced_switch/DebouncedSwitch.v"

// Slow enable (~1 Hz at 25 MHz). Manual uses clk_div; same idea.
module clk_en_1hz (
    input  wire CLK,
    input  wire rst,
    output reg  clk_en
);
  localparam integer CLK_FREQ = 25_000_000;
  reg [24:0] count;

  always @(posedge CLK) begin
    if (rst) begin
      count  <= 25'd0;
      clk_en <= 1'b0;
    end else if (count == CLK_FREQ - 1) begin
      count  <= 25'd0;
      clk_en <= 1'b1;
    end else begin
      count  <= count + 25'd1;
      clk_en <= 1'b0;
    end
  end
endmodule

module FsmTurnLight (
    input  wire CLK,
    input  wire SW1,   // left
    input  wire SW2,   // right
    input  wire SW3,   // reset (active high while pressed)
    output wire LED1,
    output wire LED2,
    output wire LED3,
    output wire LED4
);

  //--------------------------------------------------------------------
  // Patterns: LED1..LED4 as {LED4,LED3,LED2,LED1} bit order in bus
  //   Left  grow: 0001 → 0011 → 0111 → 1111
  //   Right grow: 1000 → 1100 → 1110 → 1111   (bit-reverse of left)
  //--------------------------------------------------------------------
  localparam [3:0]
    P_OFF = 4'b0000,
    P_L1  = 4'b0001,
    P_L2  = 4'b0011,
    P_L3  = 4'b0111,
    P_L4  = 4'b1111,
    P_R1  = 4'b1000,
    P_R2  = 4'b1100,
    P_R3  = 4'b1110,
    P_R4  = 4'b1111;

  localparam [3:0]
    S_IDLE = 4'd0,
    S_L1   = 4'd1,
    S_L2   = 4'd2,
    S_L3   = 4'd3,
    S_L4   = 4'd4,
    S_R1   = 4'd5,
    S_R2   = 4'd6,
    S_R3   = 4'd7,
    S_R4   = 4'd8;

  wire rst = SW3; // held = reset; use a clean button or debounce if noisy
  wire left_raw  = SW1;
  wire right_raw = SW2;
  wire left_db, right_db;
  wire clk_en;

  reg [3:0] state_p, state_n;
  reg [3:0] lights; // Moore outputs → LEDs

  DebouncedSwitch u_db_left (
      .CLK(CLK),
      .SW(left_raw),
      .d_SW(left_db)
  );

  DebouncedSwitch u_db_right (
      .CLK(CLK),
      .SW(right_raw),
      .d_SW(right_db)
  );

  clk_en_1hz u_div (
      .CLK(CLK),
      .rst(rst),
      .clk_en(clk_en)
  );

  //--------------------------------------------------------------------
  // 1) State register — advance only on clk_en (single clock domain)
  //--------------------------------------------------------------------
  always @(posedge CLK) begin
    if (rst)
      state_p <= S_IDLE;
    else if (clk_en)
      state_p <= state_n;
  end

  //--------------------------------------------------------------------
  // 2) Next-state logic (combinational)
  //    Policy: left∧right in IDLE → stay IDLE
  //    Mid-sequence: ignore left/right (finish pattern)
  //--------------------------------------------------------------------
  always @(*) begin
    state_n = state_p;
    case (state_p)
      S_IDLE: begin
        if (left_db && !right_db)
          state_n = S_L1;
        else if (right_db && !left_db)
          state_n = S_R1;
        else
          state_n = S_IDLE; // none, or both
      end

      S_L1: state_n = S_L2;
      S_L2: state_n = S_L3;
      S_L3: state_n = S_L4;
      S_L4: state_n = S_IDLE;

      S_R1: state_n = S_R2;
      S_R2: state_n = S_R3;
      S_R3: state_n = S_R4;
      S_R4: state_n = S_IDLE;

      default: state_n = S_IDLE;
    endcase
  end

  //--------------------------------------------------------------------
  // 3) Output logic (Moore — lights from present state only)
  //--------------------------------------------------------------------
  always @(*) begin
    case (state_p)
      S_IDLE: lights = P_OFF;
      S_L1:   lights = P_L1;
      S_L2:   lights = P_L2;
      S_L3:   lights = P_L3;
      S_L4:   lights = P_L4;
      S_R1:   lights = P_R1;
      S_R2:   lights = P_R2;
      S_R3:   lights = P_R3;
      S_R4:   lights = P_R4;
      default: lights = P_OFF;
    endcase
  end

  assign LED1 = lights[0];
  assign LED2 = lights[1];
  assign LED3 = lights[2];
  assign LED4 = lights[3];

endmodule
