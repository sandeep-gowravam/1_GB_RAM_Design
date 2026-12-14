module memory(
input wire clk,
input wire we,
input wire rst,
input wire [29:0]addr,
input wire [7:0]din,
output reg [7:0]dout
);
reg [7:0] mem [0:(1024**3)-1];
always @(posedge clk or posedge rst)
begin
    if (rst)
        begin
            dout <= 8'b0;
        end
    else if(we)
        begin
            mem[addr]<=din;
        end
    else
        begin
            dout <= mem[addr];
        end
end
endmodule