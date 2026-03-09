/******************************************************************************
 Module Name : wallace_mul_timing
 Description :
    this module is to calculate the timing.
*******************************************************************************/
module wallace_mul_timing
    (
        input  logic        clk,
        input  logic signed [31:0] a_i, b_i,
        output logic signed [31:0] mul_o,
        output logic        overflow_o
    );
    logic signed [31:0] a_reg, b_reg;
    logic is_negative_reg;
    logic signed [63:0] mul_temp;

    logic signed [63:0] mul_signed_reg;

    always_ff @(posedge clk) begin //input registers
        if (!reset_n) begin
            a_reg <= 32'd0;
            b_reg <= 32'd0;
            is_negative_reg <= 1'b0;
        end else begin
            a_reg <= a_i[31] ? (~a_i + 1) : a_i; // if a is negative, take 2s comp
            b_reg <= b_i[31] ? (~b_i + 1) : b_i; // if b is negative, take 2s comp
            is_negative_reg <= a_i[31] ^ b_i[31];
        end
    end
    
    logic [31:0] P_LL, P_LH, P_HL, P_HH; //P_LL = A_L * B_L)
    wallace_mul_16 mul_LL (.a_i(a_reg[15:0]), .b_i(b_reg[15:0]), .mul_o(P_LL));
    wallace_mul_16 mul_LH (.a_i(a_reg[15:0]), .b_i(b_reg[31:16]), .mul_o(P_LH));
    wallace_mul_16 mul_HL (.a_i(a_reg[31:16]), .b_i(b_reg[15:0]), .mul_o(P_HL));
    wallace_mul_16 mul_HH (.a_i(a_reg[31:16]), .b_i(b_reg[31:16]), .mul_o(P_HH));

    //P = P_LL * 2^0 + P_LH * 2^4 + P_HL* 2^4 + P_HH * 2^8
    logic [63:0] temp_LL, temp_LH, temp_HL, temp_HH;
    assign temp_LL = {32'b0, P_LL}; //Shift left by 32
    assign temp_LH = {16'b0, P_LH, 16'b0}; //Shift left by 16
    assign temp_HL = {16'b0, P_HL, 16'b0}; //Shift left by 16
    assign temp_HH = {P_HH, 32'b0}; //Shift left by 32

    assign mul_temp = temp_LL + temp_LH + temp_HL + temp_HH;

    always_ff @(posedge clk) begin //output registers
        if (!reset_n) begin
            mul_signed_reg <= 64'd0;
        end else begin
            mul_signed_reg <= is_negative_reg ? (~mul_temp + 1) : mul_temp;
        end
    end
    assign mul_o = mul_signed_reg[31:0];
    assign overflow_o = is_negative_reg ? ~(&mul_signed_reg[63:31]) : |mul_signed_reg[63:31];
`ifdef REGOUT
    // Output registers
    always_ff @(posedge clk) begin
        mul_o <= mul_signed_reg[31:0];
        overflow_o <= overflow_o;
    end

`endif
endmodule
