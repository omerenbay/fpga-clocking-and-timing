`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module      : clk_divider
// Description : Counter-based clock divider.
//               The counter counts CLK_DIV input clock cycles, then clk_out is
//               toggled. One output period = one HIGH half + one LOW half
//               = 2 * CLK_DIV input cycles, so
//
//                   f_out = f_in / (2 * CLK_DIV)   (duty cycle = 50 %)
//
//               Examples for f_in = 100 MHz:
//                   CLK_DIV = 50          -> 1 MHz
//                   CLK_DIV = 250_000     -> 200 Hz
//                   CLK_DIV = 500_000     -> 100 Hz
//                   CLK_DIV = 50_000_000  -> 1 Hz
//
//               Reset is active-high and SYNCHRONOUS to clk_in.
//////////////////////////////////////////////////////////////////////////////////

module clk_divider #(
    parameter [27:0] CLK_DIV = 28'd100     // input cycles per half period
)
(
    input      clk_in,
    input      rst,
    output reg clk_out
);

    reg [27:0] counter;

    always @(posedge clk_in)
    begin
        if (rst)
        begin
            counter <= 28'd0;
            clk_out <= 1'b0;
        end
        else
        begin
            if (counter == CLK_DIV - 1)
            begin
                counter <= 28'd0;           // half period finished
                clk_out <= ~clk_out;        // toggle the output clock
            end
            else
            begin
                counter <= counter + 1'b1;
            end
        end
    end

endmodule
