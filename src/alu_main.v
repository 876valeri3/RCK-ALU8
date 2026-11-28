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
