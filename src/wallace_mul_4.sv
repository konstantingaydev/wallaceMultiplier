/******************************************************************************
 Module Name : WallaceMul4
 Description :
	 This module implements a 4-bit Wallace tree multiplier.
    It takes in two 4-bit numbers and produces an 8-bit product.
*******************************************************************************/

module wallace_mul_4
    (
	    input  logic [3:0]	a_i, b_i,
	    output logic [7:0]	mul_o
    );
    logic [3:0] sum1, sum2; // Sum outputs from the adders
    logic [3:0] carry1, carry2; // Carry outputs from the adders
	logic[0:3] [3:0] pp; // pp[i,j] = a[i] & b[j]
    logic [6:0] mul_0, mul_1; // Intermediate product values, to be summed with rca
	for (genvar i = 0; i < 4; i++) begin
		for (genvar j = 0; j < 4; j++) begin
			assign pp[i][j] = a_i[i] & b_i[j];
		end
	end

    // Total 16 PPs (pp[0][0] to pp[3][3])
    // The columns of equal weight are:
    // W0: pp[0][0] 
    // W1: pp[0][1], pp[1][0] 
    // W2: pp[0][2], pp[1][1], pp[2][0] 
    // W3: pp[0][3], pp[1][2], pp[2][1], pp[3][0] 
    // W4: pp[1][3], pp[2][2], pp[3][1]
    // W5: pp[2][3], pp[3][2]
    // W6: pp[3][3]

    //layer 1
    half_adder ha1 (.a(pp[0][1]), .b(pp[1][0]), .sum(sum1[0]), .carry(carry1[0]));
    full_adder fa1 (.a(pp[0][2]), .b(pp[1][1]), .cin(pp[2][0]), .sum(sum1[1]), .cout(carry1[1]));
    full_adder fa2 (.a(pp[0][3]), .b(pp[1][2]), .cin(pp[2][1]), .sum(sum1[2]), .cout(carry1[2]));
    full_adder fa3 (.a(pp[1][3]), .b(pp[2][2]), .cin(pp[3][1]), .sum(sum1[3]), .cout(carry1[3]));
    //layer 2
    half_adder ha2 (.a(sum1[1]), .b(carry1[0]), .sum(sum2[0]), .carry(carry2[0]));
    full_adder fa4 (.a(sum1[2]), .b(carry1[1]), .cin(pp[3][0]), .sum(sum2[1]), .cout(carry2[1]));
    half_adder ha3 (.a(sum1[3]), .b(carry1[2]), .sum(sum2[2]), .carry(carry2[2]));
    full_adder fa5 (.a(pp[2][3]), .b(pp[3][2]), .cin(carry1[3]), .sum(sum2[3]), .cout(carry2[3]));

    assign mul_0[0] = pp[0][0];
    assign mul_0[1] = sum1[0];
    assign mul_0[2] = sum2[0];
    assign mul_0[3] = sum2[1];
    assign mul_0[4] = sum2[2];
    assign mul_0[5] = sum2[3];
    assign mul_0[6] = pp[3][3];
    assign mul_1 = { carry2[3], carry2[2], carry2[1], carry2[0], 3'b000 };
    assign mul_o = mul_0 + mul_1; // final addition using built-in adder

endmodule
