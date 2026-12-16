`timescale 1ns/1ps
module tb_vending;
reg clk=0,rst_n=0,promo=0,service=0,insert=0,buy=0,cancel=0;
reg [1:0] selection=0,denomination=0;
wire [3:0] balance,returned,error_code;wire [2:0] a,b,c,state;wire [1:0] dispensed;wire locked,refund;
always #5 clk=~clk;
vending_core #(.CLOCK_HZ(20)) dut(clk,rst_n,selection,denomination,promo,service,insert,buy,cancel,balance,returned,a,b,c,state,error_code,dispensed,locked,refund);
task push_insert; begin @(negedge clk);insert=1;@(negedge clk);insert=0; end endtask
task push_buy; begin @(negedge clk);buy=1;@(negedge clk);buy=0; end endtask
task push_cancel; begin @(negedge clk);cancel=1;@(negedge clk);cancel=0; end endtask
task check;input ok;begin if(!ok) begin $display("FAIL t=%0t state=%d bal=%d ret=%d",$time,state,balance,returned);$fatal;end end endtask
initial begin
 #15;rst_n=1;#15;check(state==0 && a==5 && b==5 && c==5);
 denomination=2;selection=1;push_insert;check(balance==5 && state==1);push_buy;check(state==2 && b==4 && returned==1 && balance==0);
 wait(state==3);check(returned==1);wait(state==0);
 promo=1;selection=0;denomination=1;push_insert;promo=0;push_buy;check(state==2 && a==4 && returned==0);wait(state==0);
 denomination=2;push_insert;push_cancel;check(state==3 && returned==5 && refund);wait(state==0);
 denomination=0;selection=2;push_insert;push_buy;check(state==4 && error_code==12 && balance==1 && c==5);wait(state==1);push_cancel;wait(state==0);
 service=1;repeat(3) @(negedge clk);check(state==5);push_buy;check(a==5 && b==5 && c==5);service=0;repeat(3) @(negedge clk);check(state==0);
 denomination=2;push_insert;push_insert;push_insert;check(balance==15);denomination=0;push_insert;check(state==4 && error_code==15 && balance==15);wait(state==1);push_cancel;wait(state==0);
 denomination=0;push_insert;wait(state==3);check(returned==1 && refund && balance==0);wait(state==0);
 denomination=3;push_insert;check(state==4 && error_code==14 && balance==0);wait(state==0);
 selection=0;denomination=2;repeat(5) begin push_insert;push_buy;wait(state==0);end
 check(a==0);push_insert;push_buy;check(state==4 && error_code==13 && balance==5 && a==0);push_cancel;wait(state==0);
 $display("PASS purchase, change, promo lock, refund, shortage, restock, overflow, timeout, invalid and sold out");$finish;
end
initial begin #1000000;$display("FAIL timeout");$fatal;end
endmodule
