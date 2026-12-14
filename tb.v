`timescale 1ns/1ps
module tb_memory;
reg clk;
reg we;
reg rst;
reg [7:0] din;
reg [29:0] addr;
wire [7:0] dout;
memory uut (
.clk(clk),
.we(we),
.din(din),
.dout(dout),
.addr(addr),
.rst(rst)
);
initial clk=0;
always #5 clk = ~clk;
initial 
    begin
        we = 0;
        din = 0;
        addr = 0;
        rst = 1;
        #10;
        rst = 0;
        we = 1;
        addr = 30'd1;
        din =8'd50;
        #10;
        we =1;
        addr = (1024**3)-1;
        din = 8'd60;
        #10
        din = 0;
        we = 0;
        addr = 30'd1;
        #10
        $display("Data at the Address 1 = %d (We Given 50)",dout);
        addr = (1024**3)-1;
        #10
        $display("Data at Last Address  = %d (We Given 60)",dout);
        #10;
        $finish;
    end
endmodule