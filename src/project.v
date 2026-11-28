/*
 * Copyright (c) 2026 Kayla Hewan
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_876valeri3_alu (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

  reg  [7:0] acc;
  reg        exec_prev;
  wire [7:0] alu_result;
  wire       alu_carry;
  wire       alu_zero;

  alu_main u_alu (
      .a      (acc),
      .b      (ui_in),
      .opcode (uio_in[3:0]),
      .result (alu_result),
      .carry  (alu_carry),
      .zero   (alu_zero)
  );

  wire exec       = uio_in[4];
  wire exec_pulse = exec & ~exec_prev;

  always @(posedge clk) begin
    if (!rst_n) begin
      acc       <= 8'b0000_0000;
      exec_prev <= 1'b0;
    end else begin
      exec_prev <= exec;
      if (exec_pulse) begin
        acc <= alu_result;
      end
    end
  end

  assign uo_out  = acc;
  assign uio_out = {alu_zero, alu_carry, 6'b00_0000};
  assign uio_oe  = 8'b1100_0000;

  wire _unused = &{ena, uio_in[7:5], 1'b0};

endmodule

