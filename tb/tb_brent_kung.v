`timescale 1ns/1ps
module tb_brent_kung_8;
    reg [7:0] a, b;
    reg       cin;
    wire [7:0] sum;
    wire       cout;

    brent_kung_8 U (a,b,cin,sum,cout);

    initial begin
        cin = 0;
        a = 8'h00; b = 8'h00; #10;
        a = 8'h05; b = 8'h03; #10;    // 5 + 3 = 8
        a = 8'hFF; b = 8'h01; #10;    // 255 + 1 = 0 (carry)
        a = 8'h7F; b = 8'h01; #10;    // 127 + 1 = 128
        $stop;
    end
endmodule

