// Arty S7-25 board wrapper around the generated JOP BRAM top.
// BTN0 (G15) is active high on this board; JOP's generated 'resetn' is
// active low and only resets the 12 MHz-domain LED heartbeat/sync logic
// (the CPU itself is held in reset by the MMCM lock + power-up counter).
module arty_s7_top (
  input  wire       clk12,
  input  wire       btn0,
  input  wire       uart_rxd_in,   // FTDI TX -> FPGA RX (R15)
  output wire       uart_txd_out,  // FPGA TX (T15) -> FTDI RX
  output wire [3:0] led
);
  JopBramArtyS7Top jop (
    .clk     (clk12),
    .resetn  (~btn0),
    .ser_rxd (uart_rxd_in),
    .ser_txd (uart_txd_out),
    .led     (led)
  );
endmodule
