module half_adder
(
    input  logic a,
    input  logic b,
    output logic sum,
    output logic carry
);
    assign sum = a ^ b;
    assign carry = a & b;
endmodule

module full_adder
(
    input  logic a,
    input  logic b,
    input  logic cin,
    output logic sum,
    output logic cout
);
    assign sum = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule

// module ripple_carry_adder_7
// (
//     input  logic [6:0] a,
//     input  logic [6:0] b,
//     output logic [7:0] sum
// );
//     logic [6:0] carry;
//     assign sum[0] = a[0] ^ b[0];
//     assign carry[0] = a[0] & b[0];
//     genvar i;
//     generate
//         for (i = 1; i < 7; i++) begin : RCA_GEN
//             assign sum[i] = a[i] ^ b[i] ^ carry[i-1];
//             assign carry[i] = (a[i] & b[i]) | (b[i] & carry[i-1]) | (a[i] & carry[i-1]);
//         end
//     endgenerate
//     assign sum[7] = carry[6];
// endmodule