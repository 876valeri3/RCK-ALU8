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

module alu_main (
  input wire [7:0] a,
  input wire [7:0] b,
  input wire [3:0] opcode,
  output reg [7:0] result,
  output wire carry, 
  output zero
);
  wire [8:0] add_ext = {1'b0, a} + {1'b0, b};
  wire [8:0] sub_ext = {1'b0, a} - {1'b0, b};

  always @(*) begin
    case (opcode) 
      4'b0000: result = add_ext[7:0];
      4'b0001: result = sub_ext[7:0];
      4'b0010: result = a&b;
      4'b0011: result = a|b;
      4'b0100: result = a^b;
      4'b0101: result = ~(a&b);
      4'b0110: result = ~(a|b);
      4'b0111: result = ~a;
      4'b1000: result = a<<1;
      4'b1001: result = a>>1;
      4'b1010: result = a+8'd1;                           
      4'b1011: result = a-8'd1;    
      4'b1100: result = {7'b0, (a>b)};
      4'b1101: result = {7'b0, (a==b)};  
      4'b1110: result = a;
      4'b1111: result = b;
      default: result = 8'd0;
    endcase
  end
  
  assign zero  = (result == 8'b0000_0000);
  assign carry = ((opcode == 4'b0000) & add_ext[8]) | ((opcode == 4'b0001) & sub_ext[8]);
  
endmodule
