// Three-tap Q3 FIR: y = clamp(quantize((3*x + 5*x1 + 2*x2)/8)).
// Inputs and outputs are signed 8-bit integers. Valid gaps hold input history.
module fir3 #(parameter bit ROUND = 1)(
  input logic clk, rst, valid,
  input logic signed [7:0] x,
  output logic y_valid,
  output logic signed [7:0] y
);
  logic signed [7:0] x1, x2;
  integer signed acc, mag, q;
  always @* begin
    acc = 3*$signed(x) + 5*$signed(x1) + 2*$signed(x2);
    mag = (acc < 0) ? -acc : acc;
    // Truncate toward zero, or round to nearest with ties away from zero.
    q = (mag + (ROUND ? 4 : 0)) >>> 3;
    if (acc < 0) q = -q;
    if (q > 127) q = 127;
    if (q < -128) q = -128;
  end
  always_ff @(posedge clk) begin
    if (rst) begin
      x1 <= 0;
      x2 <= 0;
      y <= 0;
      y_valid <= 0;
    end else begin
      y_valid <= valid;
      if (valid) begin
        x2 <= x1;
        x1 <= x;
        y <= q[7:0];
      end
    end
  end
endmodule
