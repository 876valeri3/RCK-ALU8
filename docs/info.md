## How it works

It is capable of doing 16 arithmetic, bitwise, shift and comparison operations between the internal accumalator and the external 8-bit input. When you press the EXEC button, it triggers a rising-edge pulse detector so that holding the button down executes the selected operation once, which latches the new results into ACC on the next clock edge. The current value of ACC is then continuously driven to the output pins alongside live carry and zero status flags.

| Opcode | Operation |
|---|---|
| 0000 | ADD | 
| 0001 | SUB |
| 0010 | AND |
| 0011 | OR |
| 0100 | XOR |
| 0101 | NAND |
| 0110 | NOR |
| 0111 | NOT ACC |
| 1000 | Shift left |
| 1001 | Shift right |
| 1010 | INC |
| 1011 | DEC |
| 1100 | ACC > B |
| 1101 | ACC = B |
| 1110 | Pass ACC |
| 1111 | LOAD B |

## How to test

1. Pull rst_n low (0) for a few clock cycles to clear ACC to 0, then set rst_n high (1).
2. Place the 8-bit operand B on ui[7:0] and select the 4-bit operation on uio[3:0].
3. Pulse EXEC (uio[4]) from 0 to 1 and back to 0.
4. Read the updated 8-bit accumulator value on uo[7:0] and check the status flags on uio[6] (carry) and uio[7] (zero).
5. Just as an example, you can set ui = 8'd5, uio[3:0] = 4'b1111 (LOAD B), and pulse uio[4] (uo becomes 5). Next, set ui = 8'd3, uio[3:0] = 4'b0000 (ADD), and pulse uio[4] (uo updates to 8).

## External hardware

Special hardware isn't required for testing. Mainly, use switches for B (ui) and the opcode (uio[3:0]), a push button for EXEC (uio[4]), and LEDs on uo[7:0] and uio[7:6]. The EXEC button should be debounced  or one press may run the operation more than once.
