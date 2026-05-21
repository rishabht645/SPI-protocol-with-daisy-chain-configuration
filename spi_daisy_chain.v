module spi_master (
    input newd,
    input clk,
    input sdi,
    input [7:0] din,
    output reg sdo = 0,
    output reg cs = 1,
    output reg sclk = 0,
    output [7:0] dout 
);

    integer clk_count = 0;

    ////////////////SCLK LOGIC///////////////
    always @(posedge clk) begin
        if (clk_count == 3) begin
            clk_count <= 0;
            sclk <= ~sclk;
        end
        else begin
            clk_count <= clk_count + 1;
            sclk <= sclk;
        end
    end
    ////////////////SCLK LOGIC///////////////

    parameter SAMPLE = 0, SEND = 1, COLLECT = 2, WAIT = 3;

    reg [1:0] state = SAMPLE;
    reg [7:0] dout_t = 0;
    integer count = 1;

    ////////////////FSM LOGIC////////////////
    always @(posedge sclk) begin
        case (state)
            SAMPLE : begin
                if (newd == 1) begin
                    state <= SEND;
                    count <= 1;
                    cs <= 0;
                    sdo <= din[0];
                end
                else begin
                    state <= SAMPLE;
                    cs <= 1;
                end
            end

            SEND : begin
                if (count <= 7) begin
                    sdo <= din[count];
                    count <= count + 1;
                    state <= SEND;
                end
                else begin
                    count <= 1;
                    cs <= 0;
                    state <= WAIT;
                end
            end

            WAIT : begin
                state <= COLLECT;
                dout_t <= {sdi, dout_t[7:1]};
            end

            COLLECT : begin
                if (count <= 7) begin
                    dout_t <= {sdi, dout_t[7:1]};
                    count <= count + 1;
                    state <= COLLECT;
                end
                else begin
                    state <= SAMPLE;
                    cs <= 1;
                    count <= 0;
                end
            end
            default: state <= SAMPLE;
        endcase
    end
    ////////////////FSM LOGIC////////////////

    assign dout = ((state == COLLECT) & (count == 8)) ? dout_t : 8'h00;

endmodule

module spi_slave (
    input cs,
    input sclk,
    input sdi,
    output reg sdo
);
    parameter IDLE = 0, COLLECT_S = 1, SEND_S = 2;
    reg [7:0] data_in = 0;
    reg [7:0] dout_s = 0;
    integer count = 1;
    reg [1:0] state = IDLE;
    reg newd = 0;

    always @(negedge sclk) begin
        case (state)
            IDLE : begin
                newd <= 0;
                if (cs == 0) begin
                    data_in <= {sdi,data_in[7:1]};
                    count <= 1;
                    state <= COLLECT_S;
                    sdo <= 0;
                end
                else begin
                    state <= IDLE;
                end
            end

            COLLECT_S : begin
                if (count <= 7) begin
                    data_in <= {sdi,data_in[7:1]};
                    state <= COLLECT_S;
                    count <= count + 1;
                end
                else begin
                    state <= SEND_S;
                    count <= 1; // CHANGE
                    newd <= 1;
                    dout_s <= data_in;
                    sdo <= data_in[0];
                end
            end

            SEND_S : begin
                if (count <= 7) begin
                    sdo <= dout_s[count];
                    count <= count + 1;
                    state <= SEND_S;
                end
                else begin
                    state <= IDLE;
                    count <= 0;
                end
            end

            default: state <= IDLE;
        endcase
    end
endmodule

module daisy_c_top (
    input clk, newd, 
    input [7:0] din,
    output [7:0] dout
);

    wire sdi, sdo, cs, sclk;

    spi_master MASTER (newd, clk, sdi, din, sdo, cs, sclk, dout);
    spi_slave SLAVE(cs, sclk, sdo, sdi);
    
endmodule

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