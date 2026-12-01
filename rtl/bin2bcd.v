`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module      : bin2bcd  (provided on Ninova, comments added)
// Description : 14-bit binary -> 4-digit BCD converter, Double Dabble
//               (shift-and-add-3) algorithm. Purely combinational: the for
//               loop is unrolled by synthesis into 14 stages of adders/MUXes.
//
//               Each iteration: if any BCD digit >= 5, add 3 to it, then shift
//               the whole BCD register left by one and bring in the next input
//               bit (MSB first). Adding 3 before the shift = adding 6 after the
//               shift, which is exactly the correction that makes a 4-bit digit
//               that reached 10..15 carry into the next decimal digit.
//
//               Note: 14 bits can hold up to 16383 (5 decimal digits) but the
//               stopwatch counter never exceeds 9999, so 4 digits are enough.
//////////////////////////////////////////////////////////////////////////////////

module bin2bcd
(
    input      [13:0] bin,
    output reg [15:0] bcd
);

    integer i;

    always @(bin)
    begin
        bcd = 0;
        for (i = 0; i < 14; i = i + 1)                          // once per input bit
        begin
            if (bcd[3:0]   >= 5) bcd[3:0]   = bcd[3:0]   + 3;   // ones
            if (bcd[7:4]   >= 5) bcd[7:4]   = bcd[7:4]   + 3;   // tens
            if (bcd[11:8]  >= 5) bcd[11:8]  = bcd[11:8]  + 3;   // hundreds
            if (bcd[15:12] >= 5) bcd[15:12] = bcd[15:12] + 3;   // thousands
            bcd = {bcd[14:0], bin[13-i]};                       // shift in next bit (MSB first)
        end
    end

endmodule
