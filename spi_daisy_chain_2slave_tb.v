
module tb;
    reg clk = 0 , newd = 0;
    reg [7:0] din = 0;
    wire [7:0] dout;
    
    daisy_c_top dut(clk, newd, din, dout);
    
    always #5 clk = ~clk;
    
    initial begin
        repeat(3) @(posedge clk);
        newd = 1;
        din = 8'h7f;
        repeat(3) @(posedge clk);
        newd = 0;
        @(posedge dut.MASTER.cs);
        repeat(40) @(posedge clk);
        $finish;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end
    
    initial begin
        #1000000;
        $display("-------------------------");
        $display("INFINITE LOOP DETETCTED!!");
        $display("-------------------------");
        $finish;
    end
 
endmodule