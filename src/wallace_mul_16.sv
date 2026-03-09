/******************************************************************************
 Module Name : wallace_mul_16
 Description :
	 This module implements a 16-bit Wallace tree multiplier.
    It takes in two 16-bit numbers and produces a 32-bit product.
*******************************************************************************/
module wallace_mul_16
    (
        input  logic [15:0] a_i, b_i,
        output logic [31:0] mul_o
    );

    logic [15:0] P_LL, P_LH, P_HL, P_HH; //P_LL = A_L * B_L)
    wallace_mul_8 mul_LL (.a_i(a_i[7:0]), .b_i(b_i[7:0]), .mul_o(P_LL));
    wallace_mul_8 mul_LH (.a_i(a_i[7:0]), .b_i(b_i[15:8]), .mul_o(P_LH));
    wallace_mul_8 mul_HL (.a_i(a_i[15:8]), .b_i(b_i[7:0]), .mul_o(P_HL));
    wallace_mul_8 mul_HH (.a_i(a_i[15:8]), .b_i(b_i[15:8]), .mul_o(P_HH));

    //P = P_LL * 2^0 + P_LH * 2^4 + P_HL* 2^4 + P_HH * 2^8
    logic [31:0] temp_LL, temp_LH, temp_HL, temp_HH;
    assign temp_LL = {16'b0, P_LL};
    assign temp_LH = {8'b0, P_LH, 8'b0}; //Shift left by 8
    assign temp_HL = {8'b0, P_HL, 8'b0}; //Shift left by 8
    assign temp_HH = {P_HH, 16'b0}; //Shift left by 16

    assign mul_o = temp_LL + temp_LH + temp_HL + temp_HH;
endmodule