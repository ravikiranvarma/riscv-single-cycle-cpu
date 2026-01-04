
// alu_decoder.v - logic for ALU decoder

module alu_decoder (
    input            opb5,        // Opcode bit[5]
    input [2:0]      funct3,      // funct3 field
    input            funct7b5,    // funct7[5] (bit 30 of instruction)
    input [1:0]      ALUOp,       // From main decoder
    output reg [2:0] ALUControl   // ALU control output
);

always @(*) begin
    case (ALUOp)
        2'b00: ALUControl = 3'b000;             // (add) Load/Store
        2'b01: ALUControl = 3'b001;             // (sub) Branch
        default: begin
            case (funct3)
                3'b000: ALUControl = (funct7b5 & opb5) ? 3'b001 : 3'b000; // SUB / ADD
                3'b001: ALUControl = 3'b110; // SLL
                3'b010: ALUControl = 3'b101; // SLT (signed)
                3'b011: ALUControl = 3'b101; // SLTU (unsigned)
                3'b100: ALUControl = 3'b100; // XOR
                3'b101: ALUControl = 3'b111; // SRL / SRA → handled inside ALU by funct7b5
                3'b110: ALUControl = 3'b011; // OR
                3'b111: ALUControl = 3'b010; // AND
                default: ALUControl = 3'b000; // Default = ADD
            endcase
        end
    endcase
end

endmodule

