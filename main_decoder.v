
// main_decoder.v - logic for main decoder

module main_decoder (
    input  [6:0] op,                        // Opcode field
    input  [2:0] funct3,                    // funct3 field
    input        Zero, ALUR31, CarryOut,    // Zero, ALU31, CarryOut flags
    output [1:0] ResultSrc,                 // MUX select for result source
    output       MemWrite, Branch, ALUSrc,
    output       RegWrite, Jump, Jalr,
    output [1:0] ImmSrc,                    // MUX select for immediate source
    output [1:0] ALUOp                      // ALU operation control
);

reg [10:0] controls;
reg TakeBranch;

always @(*) begin
    TakeBranch = 0;
    casez (op)
        // RegWrite_ImmSrc_ALUSrc_MemWrite_ResultSrc_ALUOp_Jump_Jalr
        7'b0000011: controls = 11'b1_00_1_0_01_00_0_0; // Load Word (lw)
        7'b0100011: controls = 11'b0_01_1_1_00_00_0_0; // Store Word sw
        7'b0110011: controls = 11'b1_xx_0_0_00_10_0_0; // R–type ALU instruction
        7'b1100011: begin // branch instructions
            controls = 11'b0_10_0_0_00_01_0_0;
            case (funct3)
                3'b000 : TakeBranch = Zero;        // BEQ
                3'b001 : TakeBranch = !Zero;       // BNE
                3'b100 : TakeBranch = ALUR31;      // BLT (signed)
                3'b101 : TakeBranch = !ALUR31;     // BGE (signed)
                3'b110 : TakeBranch = !CarryOut;   // bltu (unsigned) -> branch if borrow occurred
                3'b111 : TakeBranch = CarryOut;    // bgeu (unsigned) -> branch if no borrow
            endcase
        end
        7'b0010011: controls = 11'b1_00_1_0_00_10_0_0; // I–type ALU instructions
        7'b1101111: controls = 11'b1_11_0_0_10_00_1_0; // jal ( jump and link )
        7'b1100111: controls = 11'b1_00_1_0_10_00_0_1; // jalr ( jump and link register )
        7'b0?10111: controls = 11'b1_xx_x_0_11_xx_0_0; // lui or auipc
        default:    controls = 11'bx_xx_x_x_xx_xx_x_X; // undefined instruction
    endcase
end

assign Branch = TakeBranch;

// Unpack all control bits into individual output signals
assign {RegWrite, ImmSrc, ALUSrc, MemWrite, ResultSrc,ALUOp, Jump, Jal} = controls;

endmodule

