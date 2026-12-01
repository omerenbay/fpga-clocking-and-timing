`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module      : DFF_async
// Description : Positive-edge-triggered D flip-flop with ACTIVE-LOW
//               ASYNCHRONOUS reset.
//               negedge rst is in the sensitivity list, so the block also runs
//               when rst falls: Q is cleared immediately, without waiting for
//               a clock edge.
//////////////////////////////////////////////////////////////////////////////////

module DFF_async
(
    input      clk,
    input      rst,     // active-low, asynchronous
    input      D,
    output reg Q
);

    always @(posedge clk, negedge rst)
    begin
        if (!rst)
        begin
            Q <= 1'b0;      // clear immediately, independent of clk
        end
        else
        begin
            Q <= D;         // sample D at the rising edge
        end
    end

endmodule
