module bram_clk(input clk_in, input reset, output clk_sys, output locked);
  assign clk_sys = clk_in;
  reg [3:0] c = 0; always @(posedge clk_in) if (c != 4'hf) c <= c + 1;
  assign locked = (c == 4'hf);
endmodule
