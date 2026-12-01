`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench   : shift8_tb
// Description : Serial pattern 1,0,1,1,0,0,1,0 is fed into D, one bit per
//               clock. After 8 clocks Q must be 8'b1011_0010 (first bit is now
//               at Q[7]). Then more bits are shifted in to show that the oldest
//               bit falls out of Q[7], and finally a synchronous reset clears Q.
//////////////////////////////////////////////////////////////////////////////////

module shift8_tb;

    reg        clk = 1'b0;
    reg        rst = 1'b1;
    reg        D   = 1'b0;
    wire [7:0] Q;

    reg  [7:0] serial_pattern = 8'b1011_0010;   // sent MSB first
    integer    bit_index;

    shift8 uut
    (
        .clk (clk),
        .rst (rst),
        .D   (D),
        .Q   (Q)
    );

    always #5 clk = ~clk;

    // print Q after every rising edge
    always @(posedge clk)
    begin
        #1 $display("t=%t  rst=%b D=%b  Q=%b", $time, rst, D, Q);
    end

    initial
    begin
        $timeformat(-9, 0, " ns", 12);   // print times in ns
        // hold reset for 2 clocks
        #22 rst = 1'b0;

        // shift the pattern in, change D at the falling edge (away from the
        // rising edge so the sampling moment is clear)
        for (bit_index = 7; bit_index >= 0; bit_index = bit_index - 1)
        begin
            @(negedge clk) D = serial_pattern[bit_index];
        end

        @(negedge clk);
        if (Q == serial_pattern)
            $display(">>> PASS: Q = %b after 8 shifts", Q);
        else
            $display(">>> FAIL: Q = %b, expected %b", Q, serial_pattern);

        // 3 more ones: the oldest bits fall out of Q[7]
        D = 1'b1;
        repeat (3) @(negedge clk);

        // synchronous reset in the middle of a clock period
        #2 rst = 1'b1;
        @(negedge clk) rst = 1'b0;
        D = 1'b0;
        repeat (2) @(negedge clk);
        $finish;
    end

endmodule
