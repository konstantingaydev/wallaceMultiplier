/******************************************************************************
 Module Name : wallace_mul_8
 Description :
	 This module implements a 8-bit Wallace tree multiplier.
    It takes in two 8-bit numbers and produces a 16-bit product.
*******************************************************************************/
module wallace_mul_8
    (
        input  logic [7:0] a_i, b_i,
        output logic [15:0] mul_o
    );

    logic [7:0] P_LL, P_LH, P_HL, P_HH; //P_LL = A_L * B_L)
    wallace_mul_4 mul_LL (.a_i(a_i[3:0]), .b_i(b_i[3:0]), .mul_o(P_LL));
    wallace_mul_4 mul_LH (.a_i(a_i[3:0]), .b_i(b_i[7:4]), .mul_o(P_LH));
    wallace_mul_4 mul_HL (.a_i(a_i[7:4]), .b_i(b_i[3:0]), .mul_o(P_HL));
    wallace_mul_4 mul_HH (.a_i(a_i[7:4]), .b_i(b_i[7:4]), .mul_o(P_HH));

    //P = P_LL * 2^0 + P_LH * 2^4 + P_HL* 2^4 + P_HH * 2^8
    logic [15:0] temp_LL, temp_LH, temp_HL, temp_HH;
    assign temp_LL = {8'b0, P_LL}; //Shift left by 0
    assign temp_LH = {4'b0, P_LH, 4'b0}; //Shift left by 4
    assign temp_HL = {4'b0, P_HL, 4'b0}; //Shift left by 4
    assign temp_HH = {P_HH, 8'b0}; //Shift left by 8

    assign mul_o = temp_LL + temp_LH + temp_HL + temp_HH;
endmodule