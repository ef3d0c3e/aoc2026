module tb2;
  logic        clk;
  logic        rst;
  logic        valid;
  logic [ 2:0] color;
  logic        start;
  logic        done;
  logic [63:0] total;

  greedy dut (.*);

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  string fname;
  integer fd, ch;

  initial begin
    rst   = 1;
    valid = 0;
    start = 0;
    color = 0;
    if (!$value$plusargs("input=%s", fname)) fname = "input";
    fd = $fopen(fname, "r");
    if (fd == 0) $fatal(1, "cannot open %s", fname);

    @(negedge clk) rst = 0;

    forever begin
      ch = $fgetc(fd);
      if (ch == -1) break;
      case (ch)
        "r": color = 3'd0;
        "o": color = 3'd1;
        "y": color = 3'd2;
        "g": color = 3'd3;
        "b": color = 3'd4;
        "v": color = 3'd5;
        default: continue;
      endcase
      valid = 1;
      @(negedge clk);
    end
    valid = 0;
    start = 1;
    @(negedge clk);
    start = 0;

    while (!done) @(negedge clk);

    $display("%0d", total);
    $fclose(fd);
    $finish(0);
  end
endmodule
