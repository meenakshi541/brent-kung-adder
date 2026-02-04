ghbours// brent_kung_8.v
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
    assign g=a&b;
    assign p=a^b;
    
  

    //combine neighbours
    wire [7:0]g1,p1;
   genvar i;
    generate
        for(i=0;i<8;i=i+1)begin
            if(i>=1)begin
                assign g1[i]=g[i]|(p[i]&g[i-1]);
                assign p1[i]=p[i]&p[i-1];
            end
            else begin
                assign g1[i]=g[i];
                assign p1[i]=p[i];
            end 
        end
    endgenerate

   

    //Combining endgenerate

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
