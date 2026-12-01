`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module      : shift8
// Description : 8-bit Serial-In Parallel-Out (SIPO) shift register with
//               active-high synchronous reset.
//               At every rising edge of clk the contents move one bit to the
//               left and the serial input D enters at Q[0]:
//
//                   D -> Q[0] -> Q[1] -> ... -> Q[7] -> (lost)
//////////////////////////////////////////////////////////////////////////////////

module shift8
(
    input            clk,
    input            rst,   // active-high, synchronous
    input            D,     // serial input
    output reg [7:0] Q      // parallel output
);

    always @(posedge clk)
    begin
        if (rst)
        begin
            Q <= 8'b0000_0000;
        end
        else
        begin
            // Concatenation: drop Q[7], keep Q[6:0] as the upper 7 bits,
            // put D at the bottom.
            Q <= {Q[6:0], D};
        end
    end

endmodule
