//------------------------------------------------------------------
//-- SevenSegmenDisplay — Go board project
//------------------------------------------------------------------
`default_nettype none

`include "../addr/Addr.v"

module SevenSegmenDisplayImpl (
    input  wire [3:0] digit_in,
    output is_valid_out,
    output [6:0] seven_seg_display
);
  reg [6:0] segs; // 1 = segment ON (paper table)
  assign is_valid_out = (digit_in <= 4'd9);
  assign seven_seg_display = ~segs; // Go board active-low

  always @(*) begin
    case (digit_in)
      4'd0: segs = {1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b0}; // abcdef-
      4'd1: segs = {1'b0,1'b1,1'b1,1'b0,1'b0,1'b0,1'b0}; // -bc----
      4'd2: segs = {1'b1,1'b1,1'b0,1'b1,1'b1,1'b0,1'b1}; // ab-de-g
      4'd3: segs = {1'b1,1'b1,1'b1,1'b1,1'b0,1'b0,1'b1}; // abcd--g
      4'd4: segs = {1'b0,1'b1,1'b1,1'b0,1'b0,1'b1,1'b1}; // -bc--fg
      4'd5: segs = {1'b1,1'b0,1'b1,1'b1,1'b0,1'b1,1'b1}; // a-cd-fg
      4'd6: segs = {1'b1,1'b0,1'b1,1'b1,1'b1,1'b1,1'b1}; // a-cdefg
      4'd7: segs = {1'b1,1'b1,1'b1,1'b0,1'b0,1'b0,1'b0}; // abc----
      4'd8: segs = {1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1}; // abcdefg
      4'd9: segs = {1'b1,1'b1,1'b1,1'b1,1'b0,1'b1,1'b1}; // abcd-fg
      default: segs = {1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0};
    endcase
  end

endmodule

module SevenSegmenDisplay (
  output LED1,
  output LED2,
  output S1_A, output S1_B, output S1_C, output S1_D,
  output S1_E, output S1_F, output S1_G,
  output S2_A, output S2_B, output S2_C, output S2_D,
  output S2_E, output S2_F, output S2_G,
  input SW1,
  input SW2,
  input SW3,
  input SW4,
  input CLK
);

  reg [3:0] count1 = 4'd0;
  reg [3:0] count2 = 4'd0;
  wire [4:0] sum;
  reg show_sum = 1'b0; // 0: show operands, 1: show sum
  reg pressed1 = 1'b0;
  reg pressed2 = 1'b0;
  reg pressed3 = 1'b0;
  reg pressed4 = 1'b0;

  // digits driven to the displays (operands or sum)
  wire [3:0] digit_lo = show_sum ? ((sum >= 5'd10) ? (sum - 5'd10) : sum[3:0]) : count1;
  wire [3:0] digit_hi = show_sum ? ((sum >= 5'd10) ? 4'd1 : 4'd0) : count2;

  always @(posedge CLK) begin
    if (SW1)
      pressed1 <= 1'b1;
    if (!SW1 && pressed1 == 1'b1) begin
      pressed1 <= 1'b0;
      if (count1 >= 4'd9)
        count1 <= 4'd0;
      else
        count1 <= count1 + 4'd1;
    end

    if (SW2)
      pressed2 <= 1'b1;
    if (!SW2 && pressed2 == 1'b1) begin
      pressed2 <= 1'b0;
      if (count2 >= 4'd9)
        count2 <= 4'd0;
      else
        count2 <= count2 + 4'd1;
    end

    // SW3: show add result (keep count1/count2)
    if (SW3)
      pressed3 <= 1'b1;
    if (!SW3 && pressed3 == 1'b1) begin
      pressed3 <= 1'b0;
      show_sum <= 1'b1;
    end

    // SW4: leave sum view; counts unchanged
    if (SW4)
      pressed4 <= 1'b1;
    if (!SW4 && pressed4 == 1'b1) begin
      pressed4 <= 1'b0;
      show_sum <= 1'b0;
    end
  end

  SevenSegmenDisplayImpl SSD1 (
    .digit_in(digit_hi),
    .is_valid_out(LED2),
    .seven_seg_display({S1_A, S1_B, S1_C, S1_D, S1_E, S1_F, S1_G})
  );

  SevenSegmenDisplayImpl SSD2 (
    .digit_in(digit_lo),
    .is_valid_out(LED1),
    .seven_seg_display({S2_A, S2_B, S2_C, S2_D, S2_E, S2_F, S2_G})
  );

  FourBitAddr FBA (.a(count1), .b(count2), .s(sum));

endmodule
