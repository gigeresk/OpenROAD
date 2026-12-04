module sub (a, y);
  input a;
  output y;
  INV_X1 u_inv (.A(a), .ZN(y));
endmodule

module top (in1, out1);
  input in1;
  output out1;
  wire w;
  sub u1 (.a(in1), .y(w));
  BUF_X1 u_buf (.A(w), .Z(out1));
endmodule
