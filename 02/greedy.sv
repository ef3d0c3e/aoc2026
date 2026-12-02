module greedy (
    input  logic        clk,
    input  logic        rst,
    input  logic        valid,
    input  logic [ 2:0] color,
    input  logic        start,
    output logic        done,
    output logic [63:0] total
);
  logic [31:0] cnt     [6];
  logic [ 2:0] pos;
  logic        running;

  // (p - d) mod 6
  function automatic logic [2:0] sub6(input logic [2:0] p, input logic [2:0] d);
    logic [3:0] s;
    s = {1'b0, p} + 4'd6 - {1'b0, d};
    return (s >= 4'd6) ? 3'(s - 4'd6) : 3'(s);
  endfunction

  // nearest color behind pos
  logic       found;
  logic [2:0] nd;  // 1..5, hop distance is 6 - nd
  logic [2:0] nc;

  always_comb begin
    found = 1'b0;
    nd    = 3'd0;
    nc    = pos;
    for (int d = 1; d <= 5; d++) begin
      if (!found && cnt[sub6(pos, 3'(d))] != 0) begin
        found = 1'b1;
        nd    = 3'(d);
        nc    = sub6(pos, 3'(d));
      end
    end
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      for (int i = 0; i < 6; i++) cnt[i] <= 32'd0;
      pos     <= 3'd0;  // red
      total   <= 64'd0;
      running <= 1'b0;
      done    <= 1'b0;
    end else if (valid) begin
      cnt[color] <= cnt[color] + 32'd1;
    end else if (start) begin
      running <= 1'b1;
    end else if (running && !done) begin
      if (cnt[pos] != 0) begin
        total    <= total + 64'(cnt[pos]) * 64'd6;
        cnt[pos] <= 32'd0;
      end else if (found) begin
        total   <= total + 64'(3'd6 - nd);
        cnt[nc] <= cnt[nc] - 32'd1;
        pos     <= nc;
      end else begin
        done <= 1'b1;
      end
    end
  end
endmodule
