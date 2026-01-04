  
// alu.v - ALU module

module alu #(parameter WIDTH = 32) (
    input       [WIDTH-1:0] a, b,       // operands
    input       [2:0] alu_ctrl,         // ALU control
    input       funct7b5,               // bit 30 of instruction (for SRL/SRA)
    input       [2:0] funct3,           // funct3 field (used for SLT vs SLTU)
    output reg  [WIDTH-1:0] alu_out,    // ALU output
    output      zero,                   // Zero flag
    output reg  carry_out               // Carry/borrow flag 
);

reg [WIDTH:0] tmp; // one extra bit to capture carry


always @(*) begin
    carry_out = 0; // default carry_out = 0
    case (alu_ctrl)
        3'b000: begin // ADD (a + b)
            tmp = {1'b0, a} + {1'b0, b};
            alu_out   = tmp[WIDTH-1:0];
            carry_out = tmp[WIDTH];  // carry flag for unsigned addition
        end
        3'b001: begin // SUB (a - b)
            tmp = {1'b0, a} + {1'b0, ~b} + 1'b1;
            alu_out   = tmp[WIDTH-1:0];
            carry_out = tmp[WIDTH];  // 1 = no borrow, 0 = borrow (useful for unsigned)
        end
        3'b010:  alu_out = a & b;       // AND
        3'b011:  alu_out = a | b;       // OR
        3'b100:  alu_out = a ^ b;       // XOR

        3'b101: begin // SLT / SLTU - Set Less Than (signed/unsigned) , funct3 determines whether signed or unsigned comparison
            if (funct3 == 3'b010) begin
                // SLT : signed comparison
                alu_out = ($signed(a) < $signed(b)) ? {{(WIDTH-1){1'b0}},1'b1} : {WIDTH{1'b0}};
            end else if (funct3 == 3'b011) begin
                // SLTU : unsigned comparison
                alu_out = (a < b) ? {{(WIDTH-1){1'b0}},1'b1} : {WIDTH{1'b0}};
            end else begin
                // default to 0
                alu_out = {WIDTH{1'b0}};
            end
        end

        3'b110:  alu_out = a << b[4:0]; // SLL ( Shift Left Logical )
        3'b111: begin                     // SRL or SRA (Shift Right Logical / Arithmetic)
            if (funct7b5)
                alu_out = $signed(a) >>> b[4:0];  // SRA
            else
                alu_out = a >> b[4:0];            // SRL
        end
        default: alu_out = 0;
    endcase
end

// Zero flag is set if result = 0
assign zero = (alu_out == 0) ? 1'b1 : 1'b0;

endmodule

