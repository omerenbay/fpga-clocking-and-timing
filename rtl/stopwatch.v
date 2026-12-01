`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module      : stopwatch  (provided on Ninova, completed)
// Description : 0000..9999 second counter shown on the 4 rightmost
//               seven-segment displays of the Nexys A7.
//
//   clk_in (100 MHz) --+--> CLKDIV1   (CLK_DIV_1HZ)   --> clk_out1   (1 Hz)
//                      +--> CLKDIV200 (CLK_DIV_200HZ) --> clk_out200 (200 Hz)
//
//   clk_out1   : cnt = cnt + 1 every second (0..9999, then back to 0)
//   bin2bcd    : cnt (binary) -> cnt_bcd (4 BCD digits)
//   clk_out200 : every 5 ms one digit is selected (AN) and its BCD value is
//                decoded to segments (CAT). 4 digits -> each digit is refreshed
//                at 200/4 = 50 Hz, fast enough that the eye sees all 4 lit.
//
// Changes to the provided file:
//   - Two clk_divider instances added (CLKDIV1 and CLKDIV200).
//   - CLK_DIV values made parameters so the testbench can shrink them.
//   - Blocking "AN = ..." inside the clocked block changed to "AN <= ...".
//////////////////////////////////////////////////////////////////////////////////

module stopwatch #(
    parameter [27:0] CLK_DIV_1HZ   = 28'd50_000_000,  // 100 MHz / (2*50e6) = 1 Hz
    parameter [27:0] CLK_DIV_200HZ = 28'd250_000      // 100 MHz / (2*250e3) = 200 Hz
)
(
    input            clk_in,
    input            rst,
    output reg [7:0] AN,       // Anode  : select 7-segment displays (active-low)
    output reg [6:0] CAT       // Cathode: select 7-segment LEDs     (active-low)
);

    wire        clk_out1;      // 1 sec clk (1 Hz)
    wire        clk_out200;    // 5 msec clk (200 Hz)

    reg  [13:0] cnt;           // 1 sec timer (0..9999)
    wire [15:0] cnt_bcd;       // BCD converted
    reg  [3:0]  display;       // digit currently being displayed
    reg  [1:0]  refresh_cnt;   // which of the 4 displays is active

    ///////////////////////////////////////////////
    ////****      CLOCK DIVIDERS             ****////
    ///////////////////////////////////////////////

    // CLK DIVIDER 1 Hz
    clk_divider #(
        .CLK_DIV (CLK_DIV_1HZ)
    ) CLKDIV1
    (
        .clk_in  (clk_in),
        .rst     (rst),
        .clk_out (clk_out1)
    );

    // CLK DIVIDER 200 Hz
    clk_divider #(
        .CLK_DIV (CLK_DIV_200HZ)
    ) CLKDIV200
    (
        .clk_in  (clk_in),
        .rst     (rst),
        .clk_out (clk_out200)
    );

    ///////////////////////////////////////////////

    // Binary to Decimal Conversion (Double Dabble)
    bin2bcd BIN2BCD
    (
        .bin (cnt),
        .bcd (cnt_bcd)
    );

    // Timer 1 sec
    always @(posedge clk_out1, posedge rst)
    begin
        if (rst)
        begin
            cnt <= 0;
        end
        else
        begin
            if (cnt == 9999)
                cnt <= 0;
            else
                cnt <= cnt + 1;
        end
    end

    // Refresh 7-segment displays (one digit per 5 ms)
    always @(posedge clk_out200, posedge rst)
    begin
        if (rst)
        begin
            AN          <= 8'b1111_0000;   // 4 right displays on, showing "0"
            display     <= 4'b0000;
            refresh_cnt <= 0;
        end
        else
        begin
            case (refresh_cnt)
                2'b00: begin
                    AN          <= 8'b1111_1110;      // rightmost: ones
                    display     <= cnt_bcd[3:0];
                    refresh_cnt <= refresh_cnt + 1;
                end
                2'b01: begin
                    AN          <= 8'b1111_1101;      // tens
                    display     <= cnt_bcd[7:4];
                    refresh_cnt <= refresh_cnt + 1;
                end
                2'b10: begin
                    AN          <= 8'b1111_1011;      // hundreds
                    display     <= cnt_bcd[11:8];
                    refresh_cnt <= refresh_cnt + 1;
                end
                2'b11: begin
                    AN          <= 8'b1111_0111;      // thousands
                    display     <= cnt_bcd[15:12];
                    refresh_cnt <= refresh_cnt + 1;   // 2'b11 + 1 wraps to 2'b00
                end
            endcase
        end
    end

    // Select 7-segment LEDs. CAT = {a,b,c,d,e,f,g}, 0 = segment ON
    always @(*)
    begin
        case (display)
            4'b0000: CAT = 7'b0000001; // "0"
            4'b0001: CAT = 7'b1001111; // "1"
            4'b0010: CAT = 7'b0010010; // "2"
            4'b0011: CAT = 7'b0000110; // "3"
            4'b0100: CAT = 7'b1001100; // "4"
            4'b0101: CAT = 7'b0100100; // "5"
            4'b0110: CAT = 7'b0100000; // "6"
            4'b0111: CAT = 7'b0001111; // "7"
            4'b1000: CAT = 7'b0000000; // "8"
            4'b1001: CAT = 7'b0000100; // "9"
            default: CAT = 7'b0000001; // "0"
        endcase
    end

endmodule
