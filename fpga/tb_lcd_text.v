`timescale 1ns/1ps
module tb_lcd_text;
reg clk=0,rst_n=0,refund=0;
reg [2:0] state=0;reg [1:0] product=0,sel=0;
reg [3:0] price=3,stock=5,bal=0,ret=0,err=0;
wire [7:0] data;wire en,rs,rw,on;
always #5 clk=~clk;
lcd_vending #(.PAGE_CYCLES(8)) dut(clk,rst_n,state,product,sel,price,stock,bal,ret,refund,err,data,en,rs,rw,on);
initial begin
 #2;rst_n=1;#1;
 if(dut.line1 !== "VLSI GROUP E    " || dut.line2 !== "VENDING MACHINE ") begin $display("FAIL '%s' '%s'",dut.line1,dut.line2);$fatal;end
 wait(dut.menu_page==1);#1;
 if(dut.line1 !== "MENU            " || dut.line2 !== "A BISKUIT       ") begin $display("FAIL '%s' '%s'",dut.line1,dut.line2);$fatal;end
 wait(dut.menu_page==2);#1;
 if(dut.line1 !== "HARGA 3K        " || dut.line2 !== "STOK 5          ") begin $display("FAIL '%s' '%s'",dut.line1,dut.line2);$fatal;end
 sel=1;price=3;stock=4;@(posedge clk);#1;
 if(dut.line1 !== "VLSI GROUP E    " || dut.line2 !== "VENDING MACHINE ") begin $display("FAIL '%s' '%s'",dut.line1,dut.line2);$fatal;end
 wait(dut.menu_page==2);#1;
 if(dut.line1 !== "HARGA 3K        " || dut.line2 !== "STOK 4          ") begin $display("FAIL '%s' '%s'",dut.line1,dut.line2);$fatal;end
 state=1;bal=5;#1;
 if(dut.line1 !== "HARGA 3K        " || dut.line2 !== "STOK 4          ") begin $display("FAIL '%s' '%s'",dut.line1,dut.line2);$fatal;end
 wait(dut.menu_page==1);#1;
 if(dut.line1 !== "MENU            " || dut.line2 !== "B TEH           ") begin $display("FAIL '%s' '%s'",dut.line1,dut.line2);$fatal;end
 $display("PASS LCD alternating menu and price/stock pages");$finish;
end
initial begin #10000; $display("FAIL timeout");$fatal;end
endmodule
