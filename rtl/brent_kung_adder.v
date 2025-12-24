// brent_kung_8.v
// 8-bit parallel-prefix adder (Brent-Kung style / log-stage prefix).
`timescale 1ns/1ps

module brent_kung_8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    output wire [7:0] sum,
    output wire       cout
);

    // per-bit generate and propagate
    wire [7:0] g; // generate
    wire [7:0] p; // propagate
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : gp
            assign g[i] = a[i] & b[i];
            assign p[i] = a[i] ^ b[i];
        end
    endgenerate

    // number of stages L = ceil(log2(8)) = 3
    localparam L = 3;

    // store G_stage[s][i] and P_stage[s][i] for s = 0..L
    // stage 0 = original (g,p)
    wire [7:0] G_stage [0:L];
    wire [7:0] P_stage [0:L];

    // stage 0 assign
    generate
        for (i = 0; i < 8; i = i + 1) begin : st0
            assign G_stage[0][i] = g[i];
            assign P_stage[0][i] = p[i];
        end
    endgenerate

    // compute stages s = 1..L
    // at stage s, distance d = 2^(s-1)
    genvar s;
    generate
        for (s = 1; s <= L; s = s + 1) begin : stages
            localparam integer d = (1 << (s-1));
            for (i = 0; i < 8; i = i + 1) begin : bits
                if (i >= d) begin
                    // combine node (i) with (i-d)
                    assign G_stage[s][i] = G_stage[s-1][i] | (P_stage[s-1][i] & G_stage[s-1][i-d]);
                    assign P_stage[s][i] = P_stage[s-1][i] & P_stage[s-1][i-d];
                end else begin
                    // pass through
                    assign G_stage[s][i] = G_stage[s-1][i];
                    assign P_stage[s][i] = P_stage[s-1][i];
                end
            end
        end
    endgenerate

    // carry computation:
    // carry[0] = cin
    // carry[i] = G_prefix(i-1) | (P_prefix(i-1) & cin) where
    // G_prefix(i-1) = G_stage[L][i-1], P_prefix(i-1) = P_stage[L][i-1]
    wire [8:0] carry; // carry[0..8], carry[i] = carry into bit i
    assign carry[0] = cin;
    generate
        for (i = 1; i <= 8; i = i + 1) begin : carry_compute
            assign carry[i] = G_stage[L][i-1] | (P_stage[L][i-1] & cin);
        end
    endgenerate

    // sum bits = p ^ carry_in
    generate
        for (i = 0; i < 8; i = i + 1) begin : sumbits
            assign sum[i] = p[i] ^ carry[i];
        end
    endgenerate

    assign cout = carry[8];

endmodule
