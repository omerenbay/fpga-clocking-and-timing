`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module      : DFF_sync
// Description : Positive-edge-triggered D flip-flop with ACTIVE-HIGH
//               SYNCHRONOUS reset.
//               The reset is only checked at the rising edge of clk, so it is
//               just another data input of the flip-flop (sensitivity list has
//               only clk).
//////////////////////////////////////////////////////////////////////////////////

module DFF_sync
(
    input      clk,
    input      rst,     // active-high, synchronous
    input      D,
    output reg Q
);

    always @(posedge clk)
    begin
        if (rst)
        begin
            Q <= 1'b0;      // reset takes effect only at the clock edge
        end
        else
        begin
            Q <= D;         // sample D at the rising edge
        end
    end

endmodule
