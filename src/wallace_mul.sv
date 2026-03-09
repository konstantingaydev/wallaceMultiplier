/******************************************************************************
 Module Name : wallace_mul
 Description :
	 This module implements a 32-bit Wallace tree multiplier.
    It takes in two 32-bit numbers and produces a 64-bit product but outputs the lower 32 bits only due to register constraints.
    Handles signed multiplication by finding complements if inputs are negative.
    Notes: overflow signal, if NEGATIVE result, check 63:31 for a 0 (bc of 2s comp), then take bottom 31 bits as answer, and add 1 in front to output negative answer properly.
*******************************************************************************/
module wallace_mul
    (
        input  logic [31:0] a_i, b_i,
        input  logic        a_signed, b_signed,
        input  logic        res_hi,
        output logic [31:0] mul_o,
        output logic        overflow_o
    );
    logic [31:0] a_comp, b_comp;
    logic        is_negative;
    logic [63:0] mul_unsigned, mul_signed;

    assign is_negative  = (a_i[31] & a_signed) ^ (b_i[31] & b_signed);
    assign a_comp       = (a_i[31] & a_signed) ? (~a_i + 1) : a_i; // if a is negative, take 2s comp
    assign b_comp       = (b_i[31] & b_signed) ? (~b_i + 1) : b_i; // if b is negative, take 2s comp

    
    logic [31:0] P_LL, P_LH, P_HL, P_HH; //P_LL = A_L * B_L)
    wallace_mul_16 mul_LL (.a_i(a_comp[15:0]), .b_i(b_comp[15:0]), .mul_o(P_LL));
    wallace_mul_16 mul_LH (.a_i(a_comp[15:0]), .b_i(b_comp[31:16]), .mul_o(P_LH));
    wallace_mul_16 mul_HL (.a_i(a_comp[31:16]), .b_i(b_comp[15:0]), .mul_o(P_HL));
    wallace_mul_16 mul_HH (.a_i(a_comp[31:16]), .b_i(b_comp[31:16]), .mul_o(P_HH));

    //P = P_LL * 2^0 + P_LH * 2^4 + P_HL* 2^4 + P_HH * 2^8
    logic [63:0] temp_LL, temp_LH, temp_HL, temp_HH;
    assign temp_LL = {32'b0, P_LL};
    assign temp_LH = {16'b0, P_LH, 16'b0}; //Shift left by 16
    assign temp_HL = {16'b0, P_HL, 16'b0}; //Shift left by 16
    assign temp_HH = {P_HH, 32'b0}; //Shift left by 32

    assign mul_unsigned = temp_LL + temp_LH + temp_HL + temp_HH;

    assign mul_signed   = is_negative ? (~mul_unsigned + 1) : mul_unsigned;
    assign mul_o        = res_hi ? mul_signed[63:32]: mul_signed[31:0];
    
    assign overflow_o   = ((res_hi == 0) & is_negative) ? ~(&mul_signed[63:31]) : |mul_signed[63:31];

endmodule