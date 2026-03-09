module wallace_mul_pipelined (
    input  logic        clk_i,
    input  logic        rst_ni,
    input  logic [31:0] a_i,
    input  logic [31:0] b_i,
    output logic [31:0] mul_o,
    output logic        overflow_o
);

    logic [31:0] a_reg, b_reg;
    
    wire [31:0] mul_comb_out;
    wire        overflow_comb_out; 
    wallace_mul_combinational uut (
        .a_i    (a_reg),
        .b_i    (b_reg),
        .mul_o  (mul_comb_out),
        .overflow_o (overflow_comb_out)
    );

    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            a_reg <= 32'b0;
            b_reg <= 32'b0;
            mul_o <= 32'b0; 
            overflow_o   <= 1'b0;  
        end else begin
            a_reg <= a_i;           // 1. Capture the new inputs
            b_reg <= b_i;
            mul_o <= mul_comb_out;  // 2. Capture the result from the *previous* cycle's inputs
            overflow_o <= overflow_comb_out;
        end
    end

endmodule