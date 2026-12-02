module fsm (
    input  logic        clk,
    input  logic        rst,
    input  logic        valid,
    input  logic [ 2:0] color,
    output logic [63:0] total
);
  logic [2:0] pos; // color of the current waypoint
  logic [3:0] sum; // color + 5 - pos
  logic [2:0] step; // 1..6

  always_comb begin
    sum  = {1'b0, color} + 4'd5 - {1'b0, pos};
    step = (sum >= 4'd6) ? 3'(sum - 4'd5) : 3'(sum + 4'd1);
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      pos   <= 3'd0; // red
      total <= 64'd0;
    end else if (valid) begin
      pos   <= color;
      total <= total + 64'(step);
    end
  end
endmodule
