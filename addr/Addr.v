//------------------------------------------------------------------
//-- Addr — Go board project
//------------------------------------------------------------------
`default_nettype none

module HalfAddr (
    input  a,
    input  b,
    output s0,
    output c1
);

  //    0       0       1       1
  //   +0      +1      +0      +1
  //
  // 0  0    0  1    0  1    1  0
  // c1 s0   c1 s0   c1 s0   c1 s0


  assign s0 = a ^ b;
  assign c1 = a & b;

endmodule


module FullAdder(input a, input b, input ci, output s, output co);

  assign s = a ^ b ^ ci;
  assign co = (a & ( b | ci )) | (~ a & ( b & ci ));

endmodule

module FourBitAddr(input [3:0] a, input [3:0] b, output [4:0] s);

  wire s0;
  wire s1;
  wire s2;
  wire s3;
  wire s4;
  wire c1;
  wire c2;
  wire c3;

  FullAdder FA0 (.a(a[0]), .b(b[0]), .ci(0), .s(s0), .co(c1));
  FullAdder FA1 (.a(a[1]), .b(b[1]), .ci(c1), .s(s1), .co(c2));
  FullAdder FA2 (.a(a[2]), .b(b[2]), .ci(c2), .s(s2), .co(c3));
  FullAdder FA3 (.a(a[3]), .b(b[3]), .ci(c3), .s(s3), .co(s4));

  assign s = {s4, s3, s2, s1, s0};

endmodule