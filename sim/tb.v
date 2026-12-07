`timescale 1ns/1ps
module tb;
  reg clk = 0; always #6.25 clk = ~clk;   // 80 MHz stands in for the MMCM output
  wire txd; wire [3:0] led;
  arty_s7_top dut(.clk12(clk), .btn0(1'b0), .uart_rxd_in(1'b1), .uart_txd_out(txd), .led(led));
  localparam BIT = 8680; // 115200 baud in ns
  integer i; reg [7:0] b; integer n = 0;
  initial begin
    forever begin
      @(negedge txd);
      #(BIT/2); 
      b = 0;
      for (i = 0; i < 8; i = i + 1) begin #(BIT); b[i] = txd; end
      #(BIT);
      $write("%c", b); $fflush;
      n = n + 1;
      if (n >= 110) begin $display("\n[tb] %0t ns: 110 chars received", $time); $finish; end
    end
  end
  initial begin #9000000000; $display("[tb] timeout"); $finish; end
endmodule
