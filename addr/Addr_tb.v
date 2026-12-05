//------------------------------------------------------------------
//-- Testbench for Addr.v
//------------------------------------------------------------------
`default_nettype none
`timescale 1 ns / 1 ns

module Addr_tb ();

  reg a;
  reg b;
  reg ci;
  wire s0;
  wire c1;
  wire s;
  wire co;

  reg [3:0] a4;
  reg [3:0] b4;
  wire [4:0] sum;
  integer ia;
  integer ib;

  HalfAddr UUT (
      .a (a),
      .b (b),
      .s0(s0),
      .c1(c1)
  );

  FullAdder FA (
      .a (a),
      .b (b),
      .ci(ci),
      .s (s),
      .co(co)
  );

  FourBitAddr FBA (
      .a(a4),
      .b(b4),
      .s(sum)
  );

  initial begin
    $dumpvars(0, Addr_tb);

    a = 0;
    b = 0;
    #1;
    if (c1 !== 1'b0 || s0 !== 1'b0)
      $fatal(1, "0+0 should be c1=0 s0=0, got c1=%b s0=%b", c1, s0);

    a = 0;
    b = 1;
    #1;
    if (c1 !== 1'b0 || s0 !== 1'b1)
      $fatal(1, "0+1 should be c1=0 s0=1, got c1=%b s0=%b", c1, s0);

    a = 1;
    b = 0;
    #1;
    if (c1 !== 1'b0 || s0 !== 1'b1)
      $fatal(1, "1+0 should be c1=0 s0=1, got c1=%b s0=%b", c1, s0);

    a = 1;
    b = 1;
    #1;
    if (c1 !== 1'b1 || s0 !== 1'b0)
      $fatal(1, "1+1 should be c1=1 s0=0, got c1=%b s0=%b", c1, s0);

    a  = 0;
    b  = 0;
    ci = 0;
    #1;
    if (co !== 1'b0 || s !== 1'b0)
      $fatal(1, "0+0+0 should be co=0 s=0, got co=%b s=%b", co, s);

    a  = 0;
    b  = 0;
    ci = 1;
    #1;
    if (co !== 1'b0 || s !== 1'b1)
      $fatal(1, "0+0+1 should be co=0 s=1, got co=%b s=%b", co, s);

    a  = 0;
    b  = 1;
    ci = 0;
    #1;
    if (co !== 1'b0 || s !== 1'b1)
      $fatal(1, "0+1+0 should be co=0 s=1, got co=%b s=%b", co, s);

    a  = 0;
    b  = 1;
    ci = 1;
    #1;
    if (co !== 1'b1 || s !== 1'b0)
      $fatal(1, "0+1+1 should be co=1 s=0, got co=%b s=%b", co, s);

    a  = 1;
    b  = 0;
    ci = 0;
    #1;
    if (co !== 1'b0 || s !== 1'b1)
      $fatal(1, "1+0+0 should be co=0 s=1, got co=%b s=%b", co, s);

    a  = 1;
    b  = 0;
    ci = 1;
    #1;
    if (co !== 1'b1 || s !== 1'b0)
      $fatal(1, "1+0+1 should be co=1 s=0, got co=%b s=%b", co, s);

    a  = 1;
    b  = 1;
    ci = 0;
    #1;
    if (co !== 1'b1 || s !== 1'b0)
      $fatal(1, "1+1+0 should be co=1 s=0, got co=%b s=%b", co, s);

    a  = 1;
    b  = 1;
    ci = 1;
    #1;
    if (co !== 1'b1 || s !== 1'b1)
      $fatal(1, "1+1+1 should be co=1 s=1, got co=%b s=%b", co, s);

    for (ia = 0; ia < 16; ia = ia + 1) begin
      for (ib = 0; ib < 16; ib = ib + 1) begin
        a4 = ia[3:0];
        b4 = ib[3:0];
        #1;
        if (sum !== ia + ib)
          $fatal(1, "%0d+%0d should be %0d, got %b", ia, ib, ia + ib, sum);
      end
    end

    $display("Addr_tb: all checks passed");
    $finish;
  end

endmodule
