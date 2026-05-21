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

    parameter SAMPLE = 0, SEND = 1, COLLECT = 2, WAIT = 3, SYNC1 = 4,
    SYNC2 = 5, SYNC3 = 6;

    reg [2:0] state = SAMPLE;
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
                if (count <= 7) begin
                    count <= count + 1;
                    state <= WAIT;
                end
                else begin
                    count <= 1;
                    state <= SYNC1;
                end
            end

            SYNC1 : begin
                state <= SYNC2;
            end

            SYNC2 : begin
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

module spi_slave_1 (
    input cs,
    input sclk,
    input sdi,
    output reg sdo
);
    parameter IDLE = 0, COLLECT_S = 1, SEND_S = 2, WAIT_S = 3;
    reg [7:0] data_in = 0;
    reg [7:0] dout_s = 0;
    integer count = 1;
    reg [1:0] state = IDLE;
    reg newd = 0;

    always @(negedge sclk) begin
        case (state)
            IDLE : begin
                newd <= 0;
                sdo <= 0;
                if (cs == 0) begin
                    data_in <= {sdi,data_in[7:1]};
                    count <= 1;
                    state <= COLLECT_S;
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
                    state <= WAIT_S;
                    count <= 1;
                end
            end

            WAIT_S : begin
                if (count <= 8) begin
                    count <= count + 1;
                    state <= WAIT_S;
                end
                else begin
                    state <= IDLE;
                    count <= 1;
                end
            end

            default: state <= IDLE;
        endcase
    end
endmodule

module spi_slave_2 (
    input cs,
    input sclk,
    input sdi,
    output reg sdo
);
    parameter IDLE = 0, COLLECT_S = 1, SEND_S = 2, WAIT_S = 3;
    reg [7:0] data_in = 0;
    reg [7:0] dout_s = 0;
    integer count = 1;
    reg [1:0] state = IDLE;
    reg newd = 0;

    always @(negedge sclk) begin
        case (state)
            IDLE : begin
                sdo <= 0;
                newd <= 0;
                if (cs == 0) begin
                    count <= 1;
                    state <= WAIT_S;
                end
                else begin
                    state <= IDLE;
                end
            end

            WAIT_S : begin
                if (count <= 7) begin
                    count <= count + 1;
                    state <= WAIT_S;
                end
                else begin
                    state <= COLLECT_S;
                    count <= 1;
                    data_in <= {sdi,data_in[7:1]};
                end
            end

            SEND_S : begin
                if (count <= 8) begin // MIGHT CHANGE
                    sdo <= dout_s[count - 1];
                    count <= count + 1;
                    state <= SEND_S;
                end
                else begin
                    state <= IDLE;
                    count <= 0;
                end
            end

            default: ;
        endcase
    end

    always @(posedge sclk) begin
        if (state == COLLECT_S) begin
            if (count <= 8) begin
                data_in <= {sdi,data_in[7:1]};
                state <= COLLECT_S;
                count <= count + 1;
            end
            else begin
                state <= SEND_S;
                count <= 1; 
                newd <= 1;
                dout_s <= data_in;
            end
        end
    end

endmodule

module daisy_c_top (
    input clk, newd, 
    input [7:0] din,
    output [7:0] dout
);

    wire sdi, sdo, w_o2i, cs, sclk;

    spi_master MASTER (newd, clk, sdi, din, sdo, cs, sclk, dout);
    spi_slave_1 SLAVE1(cs, sclk, sdo, w_o2i);
    spi_slave_2 SLAVE2(cs, sclk, w_o2i, sdi);

endmodule

