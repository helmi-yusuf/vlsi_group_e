`default_nettype none
// One-cycle command inputs, synchronous to clk; see docs/info.md.
module tt_um_vlsi_group_e_vending(input wire [7:0] ui_in, output wire [7:0] uo_out,
  input wire [7:0] uio_in, output wire [7:0] uio_out,uio_oe,
  input wire ena,clk,rst_n);
 wire [3:0] balance,returned,err; wire [2:0] a,b,c,state;
 wire [1:0] vend; wire locked,refund;
 vending_core #(.CLOCK_HZ(1000000)) core(clk,rst_n,ui_in[1:0],ui_in[3:2],ui_in[4],ui_in[5],
   ui_in[6]&ena,ui_in[7]&ena,uio_in[0]&ena,balance,returned,a,b,c,state,err,vend,locked,refund);
 assign uo_out={state,(state==2),(state==3 ? returned : balance)};
 assign uio_out={err,vend,locked,1'b0};
 assign uio_oe=8'b11111110;
 wire _unused = &{uio_in[7:1],a,b,c,refund,1'b0};
endmodule
`default_nettype wire
